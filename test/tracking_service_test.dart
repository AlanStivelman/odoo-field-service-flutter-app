import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/core/service_providers.dart';
import 'package:taqnix_fsm_app/core/services/connectivity_service.dart';
import 'package:taqnix_fsm_app/core/services/location_service.dart';
import 'package:taqnix_fsm_app/features/orders/models/order.dart';
import 'package:taqnix_fsm_app/features/orders/models/order_state.dart';
import 'package:taqnix_fsm_app/features/session/models/remote_config.dart';
import 'package:taqnix_fsm_app/features/tracking/data/tracking_service.dart';
import 'package:taqnix_fsm_app/features/tracking/domain/tracking_policy.dart';

import 'helpers/fake_http.dart';
import 'helpers/test_env.dart';
import 'helpers/widget_harness.dart';

class StreamLocation extends FakeLocation {
  final controller = StreamController<Fix>.broadcast();
  int starts = 0;
  LocationStreamConfig? lastConfig;
  @override
  Stream<Fix> positionStream(LocationStreamConfig config) {
    starts++;
    lastConfig = config;
    return controller.stream;
  }
}

class FakeBattery implements BatteryReader {
  int level = 80;
  bool charging = false;
  @override
  Future<({int? level, bool charging})> read() async => (level: level, charging: charging);
}

void main() {
  late TestEnv env;
  late StreamLocation location;
  late FakeBattery battery;
  late TrackingService service;
  late DateTime now;

  final siteLat = 25.2048, siteLng = 55.2708;

  setUp(() {
    now = DateTime.utc(2026, 10, 26, 9);
    env = TestEnv(clock: () => now);
    location = StreamLocation();
    battery = FakeBattery();
    service = TrackingService(
      location: location,
      repo: env.tracking,
      uploader: env.uploader,
      connectivity: ConnectivityService(),
      battery: battery,
      notificationTitle: () => 'Tracking',
      notificationText: () => 'Sharing location',
      clock: () => now,
    );
    env.http.on('POST', '/tracking/batch', (r) => FakeResponse.ok({'accepted': (r.body['points'] as List).length, 'duplicates': 0, 'rejected': 0, 'geofence': null}));
  });
  tearDown(() async {
    await service.dispose();
    await env.dispose();
  });

  Order order(OrderState state, {int id = 1}) => Order(id: id, state: state, latitude: siteLat, longitude: siteLng);

  Future<void> start({required TrackingMode mode, List<Order> active = const [], bool geofence = false, int dwell = 0}) =>
      service.update(
        signedIn: true,
        tracking: TrackingConfig(mode: mode, intervalMovingSeconds: 30, intervalIdleSeconds: 300, distanceFilterMeters: 25, batchSize: 100, workStart: 0, workEnd: 24),
        geofence: GeofenceConfig(enabled: geofence, radiusMeters: 100, dwellSeconds: dwell),
        activeOrders: active,
      );

  Fix fix(double lat, int seconds, {double? speed}) => Fix(lat: lat, lng: siteLng, accuracy: 8, speed: speed, time: DateTime.utc(2026, 10, 26, 9).add(Duration(seconds: seconds)));

  test('mode off: nothing runs', () async {
    await start(mode: TrackingMode.off, active: [order(OrderState.inProgress)]);
    expect(service.state.running, isFalse);
    expect(location.starts, 0);
    expect(service.state.idleReason, TrackingIdleReason.off);
  });

  test('on_job: starts with an active job, stops when the job ends', () async {
    await start(mode: TrackingMode.onJob);
    expect(service.state.running, isFalse);
    expect(service.state.idleReason, TrackingIdleReason.noJob);
    await start(mode: TrackingMode.onJob, active: [order(OrderState.enRoute)]);
    expect(service.state.running, isTrue);
    expect(service.state.recording, isTrue);
    expect(location.lastConfig!.distanceFilterMeters, 25);
    expect(location.lastConfig!.interval, const Duration(seconds: 30));
    expect(location.lastConfig!.notificationTitle, 'Tracking');
    await start(mode: TrackingMode.onJob, active: [order(OrderState.completed)]);
    expect(service.state.running, isFalse);
  });

  test('no permission: tracking does not start and says why', () async {
    location.accessValue = LocationAccess.denied;
    await start(mode: TrackingMode.onShift);
    expect(service.state.running, isFalse);
    expect(service.state.idleReason, TrackingIdleReason.noPermission);
  });

  test('points follow the adaptive interval, carry battery, network and order, and are queued', () async {
    await start(mode: TrackingMode.onJob, active: [order(OrderState.inProgress, id: 7)]);
    await service.debugFeed(fix(25.2000, 0, speed: 0));
    await service.debugFeed(fix(25.2000, 100, speed: 0)); // still: 300 s interval, skipped
    await service.debugFeed(fix(25.2001, 301, speed: 0));
    await service.debugFeed(fix(25.2100, 320, speed: 8)); // moving but only 19 s later
    await service.debugFeed(fix(25.2101, 340, speed: 8)); // moving, 39 s after the previous stored point
    var points = await env.tracking.nextBatch(10);
    // The queue may have been flushed by the periodic flush; count everything seen so far.
    final stored = points.length + env.http.where('POST', '/tracking/batch').fold<int>(0, (s, r) => s + (r.body['points'] as List).length);
    expect(stored, 3);
    points = [...points];
    final all = [
      for (final r in env.http.where('POST', '/tracking/batch')) ...(r.body['points'] as List).cast<Map<String, dynamic>>(),
      ...points.map((p) => p.toJson()),
    ];
    expect(all.first['battery'], 80);
    expect(all.first['order_id'], 7);
    expect(all.first['network'], isNotEmpty);
    expect(all.first['charging'], false);
  });

  test('low battery halves the frequency', () async {
    battery.level = 10;
    await start(mode: TrackingMode.onJob, active: [order(OrderState.inProgress)]);
    await service.debugFeed(fix(25.2, 0, speed: 8));
    await service.debugFeed(fix(25.21, 40, speed: 8)); // normally due after 30 s, now 60 s
    await service.debugFeed(fix(25.22, 65, speed: 8));
    final total = await env.tracking.count() + env.http.where('POST', '/tracking/batch').fold<int>(0, (s, r) => s + (r.body['points'] as List).length);
    expect(total, 2);
    expect(service.state.lowBattery, isTrue);
  });

  test('geofence works offline: arrival after the dwell time, then once', () async {
    env.http.offline = true;
    final arrivals = <ArrivalEvent>[];
    final sub = service.arrivals.listen(arrivals.add);
    await start(mode: TrackingMode.off, active: [order(OrderState.enRoute, id: 5)], geofence: true, dwell: 30);
    expect(service.state.running, isTrue, reason: 'the stream runs for the geofence even when tracking is off');
    expect(service.state.recording, isFalse, reason: 'but no points are stored');
    await service.debugFeed(fix(siteLat + 0.01, 0));
    await service.debugFeed(fix(siteLat + 0.0004, 10));
    await service.debugFeed(fix(siteLat + 0.0004, 25));
    await Future<void>.delayed(Duration.zero);
    expect(arrivals, isEmpty);
    await service.debugFeed(fix(siteLat + 0.0004, 45));
    await Future<void>.delayed(Duration.zero);
    expect(arrivals.map((a) => a.orderId), [5]);
    await service.debugFeed(fix(siteLat + 0.0004, 70));
    await Future<void>.delayed(Duration.zero);
    expect(arrivals.length, 1);
    expect(await env.tracking.count(), 0);
    await sub.cancel();
  });

  test('server hint is forwarded as an arrival event', () async {
    final arrivals = <ArrivalEvent>[];
    final sub = service.arrivals.listen(arrivals.add);
    service.reportServerHint(9, action: GeofenceAction.prompt);
    await Future<void>.delayed(Duration.zero);
    expect(arrivals.single.fromServer, isTrue);
    expect(arrivals.single.orderId, 9);
    await sub.cancel();
  });

  test('send now uploads the queue and reports the server geofence hint', () async {
    env.http.on('POST', '/tracking/batch', (r) => FakeResponse.ok({'accepted': 1, 'duplicates': 0, 'rejected': 0, 'geofence': {'order_id': 4, 'action': 'prompt'}}));
    await env.tracking.add(lat: 25, lng: 55, recordedAt: now);
    final arrivals = <ArrivalEvent>[];
    final sub = service.arrivals.listen(arrivals.add);
    final result = await service.sendNow();
    await Future<void>.delayed(Duration.zero);
    expect(result.sent, 1);
    expect(arrivals.single.orderId, 4);
    expect(await env.tracking.count(), 0);
    await sub.cancel();
  });

  group('arrival reactions (geofence.action)', () {
    Future<(ProviderContainer, Harness)> container(GeofenceAction action) async {
      final h = await Harness.create(config: sampleConfig(geofence: {'enabled': true, 'action': switch (action) { GeofenceAction.prompt => 'prompt', GeofenceAction.autoArrived => 'auto_arrived', GeofenceAction.autoStart => 'auto_start' }}));
      final c = ProviderContainer(overrides: [for (final o in h.overrides) o as dynamic], retry: (_, _) => null);
      addTearDown(c.dispose);
      await h.repos.env.orders.mergeServerOrder(TestEnv.orderJson(1, state: 'en_route'));
      return (c, h);
    }

    test('prompt: queues a dialog request, changes nothing yet', () async {
      final (c, h) = await container(GeofenceAction.prompt);
      await c.read(arrivalCoordinatorProvider).handle(const ArrivalEvent(1));
      expect(c.read(arrivalPromptProvider), [1]);
      expect(await h.repos.env.outbox.all(), isEmpty);
    });

    test('auto_arrived: enqueues a transition to arrived with source geofence', () async {
      final (c, h) = await container(GeofenceAction.autoArrived);
      await c.read(arrivalCoordinatorProvider).handle(const ArrivalEvent(1));
      final ops = await h.repos.env.outbox.all();
      expect(ops.single.payload['to'], 'arrived');
      expect(ops.single.payload['source'], 'geofence');
      expect((await h.repos.env.orders.getOrder(1))!.state, OrderState.arrived);
    });

    test('auto_start: goes through arrived to in_progress', () async {
      final (c, h) = await container(GeofenceAction.autoStart);
      await c.read(arrivalCoordinatorProvider).handle(const ArrivalEvent(1));
      final ops = await h.repos.env.outbox.all();
      expect(ops.map((o) => o.payload['to']), ['arrived', 'in_progress']);
      expect(ops.every((o) => o.payload['source'] == 'geofence'), isTrue);
      expect((await h.repos.env.orders.getOrder(1))!.state, OrderState.inProgress);
    });

    test('an order that is not en route is ignored; a repeated hint reacts once', () async {
      final (c, h) = await container(GeofenceAction.autoArrived);
      await h.repos.env.orders.mergeServerOrder(TestEnv.orderJson(2, state: 'assigned'));
      await c.read(arrivalCoordinatorProvider).handle(const ArrivalEvent(2));
      expect(await h.repos.env.outbox.all(), isEmpty);
      await c.read(arrivalCoordinatorProvider).handle(const ArrivalEvent(1));
      await c.read(arrivalCoordinatorProvider).handle(const ArrivalEvent(1));
      expect((await h.repos.env.outbox.all()).length, 1);
    });

    test('server hint with an automatic action only triggers a sync (the server already moved the order)', () async {
      final (c, h) = await container(GeofenceAction.autoStart);
      await c.read(arrivalCoordinatorProvider).handle(const ArrivalEvent(1, fromServer: true));
      expect(await h.repos.env.outbox.all(), isEmpty);
    });
  });
}
