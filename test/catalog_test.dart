import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/features/materials/domain/stock_check.dart';
import 'package:taqnix_fsm_app/features/orders/models/order.dart';
import 'package:taqnix_fsm_app/features/sync/models/sync_models.dart';

import 'helpers/test_env.dart';

void main() {
  late TestEnv env;
  setUp(() async {
    env = TestEnv();
    await env.catalog.applyDelta(CatalogDelta(products: [
      {'id': 1, 'name': 'HVAC air filter 20x25', 'default_code': 'HV-FLT-2025', 'barcode': '6291003000011', 'price': 12.5, 'uom': 'Units', 'van_qty': 10.0},
      {'id': 2, 'name': 'Run capacitor 35 µF', 'default_code': 'HV-CAP-35', 'barcode': '6291003000028', 'price': 24.0},
      {'id': 3, 'name': 'Copper pipe 15 mm (3 m)', 'default_code': 'PL-CU-15', 'barcode': '', 'price': 30.0},
    ]));
  });
  tearDown(() => env.dispose());

  test('search by name, code and barcode (every word must match)', () async {
    expect((await env.catalog.search('filter')).map((p) => p.id), [1]);
    expect((await env.catalog.search('hv-')).map((p) => p.id).toSet(), {1, 2});
    expect((await env.catalog.search('62910030000')).length, 2);
    expect((await env.catalog.search('hvac 20x')).map((p) => p.id), [1]);
    expect((await env.catalog.search('µF')).map((p) => p.id), [2]);
    expect(await env.catalog.search('nothing here'), isEmpty);
    expect((await env.catalog.search('')).length, 3, reason: 'empty query lists the catalog');
  });

  test('wildcard characters in the query are taken literally', () async {
    expect(await env.catalog.search('%'), isEmpty);
    expect(await env.catalog.search('_'), isEmpty);
  });

  test('barcode and internal reference lookups are exact', () async {
    expect((await env.catalog.byBarcode('6291003000028'))!.id, 2);
    expect((await env.catalog.byBarcode('PL-CU-15'))!.id, 3);
    expect(await env.catalog.byBarcode('629100300002'), isNull);
    expect(await env.catalog.byBarcode(' '), isNull);
  });

  test('deleted products are removed, changed ones updated', () async {
    await env.catalog.applyDelta(const CatalogDelta(products: [
      {'id': 2, 'name': 'Run capacitor 40 µF', 'default_code': 'HV-CAP-40', 'price': 26.0}
    ], deletedIds: [3]));
    expect(await env.catalog.count(), 2);
    expect((await env.catalog.byId(2))!.name, contains('40'));
  });

  test('stock already planned on other open orders is subtracted', () async {
    await env.orders.mergeServerOrder(TestEnv.orderJson(1));
    await env.orders.mergeServerOrder(TestEnv.orderJson(2));
    await env.orders.setMaterial(2, const OrderMaterial(uuid: 'x', productId: 1, qty: 4));
    expect(await env.catalog.reservedElsewhere(1, excludeOrderId: 1), 4);
    expect(await env.catalog.reservedElsewhere(1, excludeOrderId: 2), 0);
  });

  group('stock check', () {
    test('unknown stock never blocks', () {
      final c = StockCheck.of(vanQty: null, requested: 99);
      expect(c.wouldGoNegative, isFalse);
      expect(c.isBlocked(allowNegative: false), isFalse);
    });

    test('negative stock warns, and blocks only when the server forbids it', () {
      final c = StockCheck.of(vanQty: 5, reservedElsewhere: 2, requested: 4);
      expect(c.available, 3);
      expect(c.wouldGoNegative, isTrue);
      expect(c.remaining, -1);
      expect(c.isBlocked(allowNegative: true), isFalse);
      expect(c.isBlocked(allowNegative: false), isTrue);
      expect(StockCheck.of(vanQty: 5, requested: 5).wouldGoNegative, isFalse);
    });
  });
}
