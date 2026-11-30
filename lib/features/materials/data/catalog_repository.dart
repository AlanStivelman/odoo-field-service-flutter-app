import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/utils/json_utils.dart';
import '../../sync/models/sync_models.dart';
import '../models/product.dart';

/// The offline product catalog and my van stock.
class CatalogRepository {
  CatalogRepository(this._db);

  final AppDatabase _db;

  Future<int> count() async {
    final c = _db.catalogProducts.id.count();
    final q = _db.selectOnly(_db.catalogProducts)..addColumns([c]);
    return q.map((r) => r.read(c) ?? 0).getSingle();
  }

  Stream<int> watchCount() {
    final c = _db.catalogProducts.id.count();
    final q = _db.selectOnly(_db.catalogProducts)..addColumns([c]);
    return q.map((r) => r.read(c) ?? 0).watchSingle();
  }

  /// Inserts/updates products and removes the deleted ones.
  Future<void> applyDelta(CatalogDelta delta) {
    return _db.transaction(() async {
      await _db.batch((b) {
        for (final j in delta.products) {
          final p = Product.fromJson(j);
          if (p.id == 0) continue;
          b.insert(
            _db.catalogProducts,
            CatalogProductsCompanion.insert(
              id: Value(p.id),
              name: p.name,
              defaultCode: Value(p.defaultCode),
              barcode: Value(p.barcode),
              price: Value(p.price),
              uom: Value(p.uom),
              uomId: Value(asIntOrNull(j['uom_id'])),
              category: Value(p.category),
              imageUrl: Value(p.imageUrl),
              billableDefault: Value(p.billableDefault),
              tracking: Value(p.tracking),
              vanQty: Value(p.vanQty),
              updatedAt: Value(parseDate(j['updated_at'])),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      });
      if (delta.deletedIds.isNotEmpty) {
        await (_db.delete(_db.catalogProducts)..where((t) => t.id.isIn(delta.deletedIds))).go();
      }
    });
  }

  /// A single product (from `GET /catalog/lookup`) added to the local catalog.
  Future<Product> upsertProduct(Map<String, dynamic> json) async {
    await applyDelta(CatalogDelta(products: [json]));
    return Product.fromJson(json);
  }

  /// Van stock is a snapshot: listed products get their quantity, products that were listed before but are missing now
  /// are at zero. Products never listed stay "unknown".
  Future<void> applyVanStock(List<VanStockLine> lines) {
    return _db.transaction(() async {
      final listed = {for (final l in lines) l.productId: l.qty};
      await (_db.update(_db.catalogProducts)..where((t) => t.vanQty.isNotNull() & t.id.isNotIn(listed.keys)))
          .write(const CatalogProductsCompanion(vanQty: Value(0)));
      for (final e in listed.entries) {
        await (_db.update(_db.catalogProducts)..where((t) => t.id.equals(e.key))).write(CatalogProductsCompanion(vanQty: Value(e.value)));
      }
    });
  }

  /// Name / code / barcode search (case-insensitive, every word must match).
  Future<List<Product>> search(String query, {int limit = 40}) async {
    final words = query.trim().toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final select = _db.select(_db.catalogProducts);
    select.where((t) {
      Expression<bool> all = const Constant(true);
      for (final w in words) {
        final like = '%${_escape(w)}%';
        all = all & (t.name.lower().like(like, escapeChar: r'\') | t.defaultCode.lower().like(like, escapeChar: r'\') | t.barcode.like(like, escapeChar: r'\'));
      }
      return all;
    });
    select
      ..orderBy([(t) => OrderingTerm.asc(t.name)])
      ..limit(limit);
    return (await select.get()).map(_fromRow).toList();
  }

  /// Exact barcode (or internal reference) match.
  Future<Product?> byBarcode(String code) async {
    final c = code.trim();
    if (c.isEmpty) return null;
    final row = await (_db.select(_db.catalogProducts)..where((t) => t.barcode.equals(c) | t.defaultCode.equals(c))..limit(1)).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<Product?> byId(int id) async {
    final row = await (_db.select(_db.catalogProducts)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  /// Quantity of [productId] already planned on my other open orders (not yet consumed). It is subtracted from the
  /// van stock before a new line is added, because the server only books stock when an order completes.
  Future<double> reservedElsewhere(int productId, {required int excludeOrderId}) async {
    final sum = _db.orderMaterials.qty.sum();
    final q = _db.selectOnly(_db.orderMaterials)
      ..addColumns([sum])
      ..where(_db.orderMaterials.productId.equals(productId) & _db.orderMaterials.consumed.equals(false) & _db.orderMaterials.orderId.equals(excludeOrderId).not());
    return await q.map((r) => r.read(sum) ?? 0.0).getSingle();
  }

  Product _fromRow(ProductRow r) => Product(
        id: r.id,
        name: r.name,
        defaultCode: r.defaultCode,
        barcode: r.barcode,
        price: r.price,
        uom: r.uom,
        category: r.category,
        imageUrl: r.imageUrl,
        billableDefault: r.billableDefault,
        tracking: r.tracking,
        vanQty: r.vanQty,
      );

  static String _escape(String s) => s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');
}
