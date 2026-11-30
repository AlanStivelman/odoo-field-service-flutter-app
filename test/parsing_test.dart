import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/core/utils/json_utils.dart';
import 'package:taqnix_fsm_app/features/orders/models/order.dart';
import 'package:taqnix_fsm_app/features/orders/models/order_state.dart';
import 'package:taqnix_fsm_app/features/session/models/remote_config.dart';

import 'helpers/test_env.dart';

void main() {
  group('order JSON', () {
    test('an empty object does not throw and has safe defaults', () {
      final o = Order.fromJson(const {});
      expect(o.id, 0);
      expect(o.state, OrderState.draft);
      expect(o.customer, isNull);
      expect(o.materials, isEmpty);
      expect(o.hasLocation, isFalse);
      expect(o.required.any, isFalse);
    });

    test('wrong types are tolerated', () {
      final o = Order.fromJson({
        'id': '12',
        'state': 'in_progress',
        'priority': 'high',
        'latitude': '25.2',
        'longitude': 55,
        'customer': 'oops',
        'materials': 'none',
        'timer': {'running': 1, 'worked_seconds': '30'},
        'assigned_to': false,
        'invoice': false,
        'signature': false,
      });
      expect(o.id, 12);
      expect(o.state, OrderState.inProgress);
      expect(o.priority, 0);
      expect(o.latitude, 25.2);
      expect(o.longitude, 55.0);
      expect(o.customer, isNull);
      expect(o.timer.running, isTrue);
      expect(o.timer.workedSeconds, 30);
      expect(o.assignedTo, isNull);
      expect(o.invoice, isNull);
      expect(o.signature, isNull);
    });

    test('records without a uuid get a stable synthetic one', () {
      final json = TestEnv.orderJson(1, extra: {
        'materials': [
          {'uuid': '', 'id': 5, 'product_id': 9, 'name': 'Filter', 'qty': 2, 'unit_price': 12.5, 'billable': true},
        ],
        'events': [
          {'uuid': '', 'from': 'assigned', 'to': 'en_route', 'at': '2026-10-26T08:00:00Z'},
        ],
      });
      final a = Order.fromJson(json);
      final b = Order.fromJson(json);
      expect(a.materials.single.uuid, 'srv-m-5');
      expect(a.events.single.uuid, b.events.single.uuid);
      expect(a.events.single.uuid, isNotEmpty);
      expect(a.materials.single.subtotal, 25.0);
    });

    test('the live server sample parses (4 orders, offers with distance)', () {
      final data = TestEnv.fixture();
      final orders = (data['orders'] as List).map((o) => Order.fromJson(asMap(o))).toList();
      expect(orders.length, greaterThanOrEqualTo(4));
      final completed = orders.firstWhere((o) => o.state == OrderState.completed);
      expect(completed.invoice, isNotNull);
      expect(completed.signature?.signerName, isNotEmpty);
      expect(completed.events.length, greaterThan(3));
      final offers = (data['offers'] as List).map((o) => Order.fromJson(asMap(o))).toList();
      expect(offers.every((o) => o.distanceKm != null), isTrue);
      expect(offers.every((o) => o.assignedTo == null), isTrue);
    });

    test('dates: Odoo style and ISO', () {
      expect(parseDate('2026-10-26 09:30:00'), DateTime.utc(2026, 10, 26, 9, 30));
      expect(parseDate('2026-10-26T09:30:00Z'), DateTime.utc(2026, 10, 26, 9, 30));
      expect(parseDate('2026-10-26T09:30:00+02:00'), DateTime.utc(2026, 10, 26, 7, 30));
      expect(parseDate('garbage'), isNull);
      expect(parseDate(null), isNull);
      expect(formatApiDate(DateTime.utc(2026, 1, 2, 3, 4, 5)), '2026-01-02T03:04:05Z');
    });
  });

  group('config JSON', () {
    test('missing blocks fall back to defaults', () {
      final c = RemoteConfig.fromJson(const {});
      expect(c.tracking.mode, TrackingMode.off);
      expect(c.features.allowAddProducts, isTrue);
      expect(c.features.showPrices, isTrue);
      expect(c.geofence.enabled, isFalse);
      expect(c.sync.photoMaxPx, 1600);
      expect(c.map.tileUrl, contains('{z}'));
    });

    test('values are read and clamped', () {
      final c = RemoteConfig.fromJson({
        'company': {'name': 'Acme', 'currency': {'symbol': 'AED', 'position': 'after', 'decimals': 3, 'code': 'AED'}},
        'features': {'invoice': {'create': true, 'send': true}, 'allow_release': false, 'allow_decline': true},
        'tracking': {'mode': 'on_shift', 'interval_moving_s': 1, 'work_start': 7.5, 'work_end': 18.0, 'batch_size': 9999},
        'geofence': {'enabled': true, 'radius_m': 120, 'action': 'auto_start', 'dwell_s': 15},
        'hold_reasons': [
          {'id': 3, 'name': 'No access', 'requires_note': true},
        ],
        'map': {'tile_url': 'not a template'},
      });
      expect(c.currency.before, isFalse);
      expect(c.currency.decimals, 3);
      expect(c.features.invoiceCreate, isTrue);
      expect(c.features.invoicePost, isFalse);
      expect(c.features.allowRelease, isFalse);
      expect(c.features.allowDecline, isTrue);
      expect(c.tracking.intervalMovingSeconds, 5);
      expect(c.tracking.batchSize, 500);
      expect(c.geofence.action, GeofenceAction.autoStart);
      expect(c.holdReasons.single.requiresNote, isTrue);
      expect(c.holdReason(3)?.name, 'No access');
      expect(c.map.tileUrl, contains('openstreetmap'));
    });

    test('firebase app ids must match the platform', () {
      const f = FirebaseConfig(apiKey: 'k', projectId: 'p', androidAppId: '1:123:android:abc', iosAppId: '1:123:ios:def', senderId: '123');
      expect(f.isUsableOn('android'), isTrue);
      expect(f.isUsableOn('ios'), isTrue);
      const wrong = FirebaseConfig(apiKey: 'k', projectId: 'p', androidAppId: '1:123:ios:abc', senderId: '123');
      expect(wrong.isUsableOn('android'), isFalse);
      expect(const FirebaseConfig().isUsableOn('ios'), isFalse);
    });

    test('the live server config parses', () {
      final data = TestEnv.fixture();
      expect(data['catalog'], isNotNull);
    });
  });
}
