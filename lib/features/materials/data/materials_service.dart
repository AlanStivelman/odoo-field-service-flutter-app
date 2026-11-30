import 'package:uuid/uuid.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/services/connectivity_service.dart';
import '../../orders/data/job_actions.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/models/order.dart';
import '../../session/models/remote_config.dart';
import '../domain/stock_check.dart';
import '../models/product.dart';
import 'catalog_repository.dart';

enum AddResult { added, blockedByStock, notFound, unknownOffline }

class AddOutcome {
  const AddOutcome(this.result, {this.product, this.stock, this.qty = 0});
  final AddResult result;
  final Product? product;
  final StockCheck? stock;

  /// Quantity of the product on the order after adding.
  final double qty;

  bool get ok => result == AddResult.added;
}

/// Adding parts to an order: stock rules, barcode lookup (local first, then `GET /catalog/lookup`).
class MaterialsService {
  MaterialsService({
    required this.actions,
    required this.orders,
    required this.catalog,
    required this.api,
    required this.connectivity,
    required this.config,
  });

  final JobActions actions;
  final OrderRepository orders;
  final CatalogRepository catalog;
  final ApiClient api;
  final ConnectivityService connectivity;
  final RemoteConfig Function() config;

  Future<StockCheck> check(Order order, Product product, double requested) async {
    final reserved = await catalog.reservedElsewhere(product.id, excludeOrderId: order.id);
    // Prefer the freshest van quantity from the catalog.
    final fresh = await catalog.byId(product.id);
    return StockCheck.of(vanQty: fresh?.vanQty ?? product.vanQty, reservedElsewhere: reserved, requested: requested);
  }

  /// Adds [qty] of [product] (increments the line when the product is already on the order).
  Future<AddOutcome> add(Order order, Product product, {double qty = 1}) async {
    OrderMaterial? existing;
    for (final m in order.materials) {
      if (m.productId == product.id && !m.consumed) existing = m;
    }
    final total = (existing?.qty ?? 0) + qty;
    final stock = await check(order, product, total);
    if (stock.isBlocked(allowNegative: config().features.allowNegativeVanStock)) {
      return AddOutcome(AddResult.blockedByStock, product: product, stock: stock, qty: existing?.qty ?? 0);
    }
    if (existing != null) {
      await actions.saveMaterial(order.id, existing.copyWith(qty: total));
    } else {
      await actions.saveMaterial(order.id, actions.lineFor(product, qty: qty, uuid: const Uuid().v4()));
    }
    return AddOutcome(AddResult.added, product: product, stock: stock, qty: total);
  }

  /// Changes the quantity of an existing line (no stock block when decreasing).
  Future<AddOutcome> setQty(Order order, OrderMaterial line, double qty) async {
    if (qty <= 0) {
      await actions.removeMaterial(order.id, line);
      return AddOutcome(AddResult.added, qty: 0);
    }
    final product = await catalog.byId(line.productId);
    StockCheck? stock;
    if (product != null && qty > line.qty) {
      stock = await check(order, product, qty);
      if (stock.isBlocked(allowNegative: config().features.allowNegativeVanStock)) {
        return AddOutcome(AddResult.blockedByStock, product: product, stock: stock, qty: line.qty);
      }
    }
    await actions.saveMaterial(order.id, line.copyWith(qty: qty));
    return AddOutcome(AddResult.added, product: product, stock: stock, qty: qty);
  }

  /// Finds a product for a scanned or typed code: local catalog, then the server when online.
  Future<AddOutcome> addByCode(Order order, String code) async {
    final clean = code.trim();
    if (clean.isEmpty) return const AddOutcome(AddResult.notFound);
    var product = await catalog.byBarcode(clean);
    if (product == null) {
      if (!connectivity.isOnline) return const AddOutcome(AddResult.unknownOffline);
      try {
        final json = await api.catalogLookup(clean);
        if (json == null) return const AddOutcome(AddResult.notFound);
        product = await catalog.upsertProduct(json);
      } on ApiException catch (e) {
        return AddOutcome(e.isNetwork || e.isTimeout ? AddResult.unknownOffline : AddResult.notFound);
      }
    }
    return add(order, product);
  }
}
