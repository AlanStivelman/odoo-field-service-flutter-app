import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/features/session/models/remote_config.dart';
import 'package:taqnix_fsm_app/features/tracking/domain/geofence_detector.dart';
import 'package:taqnix_fsm_app/features/tracking/domain/geofence_tracker.dart';
import 'package:taqnix_fsm_app/features/tracking/domain/tracking_policy.dart';

void main() {
  const lat = 25.2048, lng = 55.2708;
  final t0 = DateTime.utc(2026, 10, 26, 9);
  // About 0.00045 degrees of latitude is 50 m.
  const near = 0.00045;

  GeofenceDetector detector({int dwell = 30}) =>
      GeofenceDetector(targetLat: lat, targetLng: lng, radiusMeters: 100, dwell: Duration(seconds: dwell));

  test('far away: no arrival', () {
    final d = detector();
    expect(d.update(lat: lat + 0.01, lng: lng, at: t0), isFalse);
    expect(d.isInside, isFalse);
  });

  test('arrival is reported once after the dwell time inside the radius', () {
    final d = detector();
    expect(d.update(lat: lat + near, lng: lng, at: t0), isFalse);
    expect(d.update(lat: lat + near, lng: lng, at: t0.add(const Duration(seconds: 10))), isFalse);
    expect(d.update(lat: lat + near, lng: lng, at: t0.add(const Duration(seconds: 31))), isTrue);
    expect(d.update(lat: lat + near, lng: lng, at: t0.add(const Duration(seconds: 60))), isFalse, reason: 'only once');
    expect(d.hasFired, isTrue);
  });

  test('leaving the radius resets the dwell timer', () {
    final d = detector();
    d.update(lat: lat + near, lng: lng, at: t0);
    d.update(lat: lat + 0.01, lng: lng, at: t0.add(const Duration(seconds: 20)));
    expect(d.update(lat: lat + near, lng: lng, at: t0.add(const Duration(seconds: 40))), isFalse);
    expect(d.update(lat: lat + near, lng: lng, at: t0.add(const Duration(seconds: 75))), isTrue);
  });

  test('a stationary phone sends no fixes: tick completes the dwell time', () {
    final d = detector();
    d.update(lat: lat + near, lng: lng, at: t0);
    expect(d.tick(t0.add(const Duration(seconds: 10))), isFalse);
    expect(d.tick(t0.add(const Duration(seconds: 31))), isTrue);
    expect(d.tick(t0.add(const Duration(seconds: 90))), isFalse);
  });

  test('zero dwell fires on the first fix inside', () {
    expect(detector(dwell: 0).update(lat: lat, lng: lng, at: t0), isTrue);
  });

  test('inaccurate fixes are ignored', () {
    final d = detector(dwell: 0);
    expect(d.update(lat: lat, lng: lng, accuracy: 900, at: t0), isFalse);
    expect(d.update(lat: lat, lng: lng, accuracy: 12, at: t0), isTrue);
  });

  test('tracker: one detector per order, per-order radius, prunes finished orders', () {
    final tracker = GeofenceTracker();
    const config = GeofenceConfig(enabled: true, radiusMeters: 100, dwellSeconds: 0);
    tracker.setTargets(const [
      GeofenceTarget(orderId: 1, lat: lat, lng: lng),
      GeofenceTarget(orderId: 2, lat: lat + 0.01, lng: lng, radiusMeters: 5000),
    ], config);
    expect(tracker.watched.toSet(), {1, 2});
    final arrived = tracker.onFix(Fix(lat: lat, lng: lng, time: t0));
    expect(arrived.toSet(), {1, 2}, reason: 'order 2 has a 5 km radius');
    tracker.setTargets(const [GeofenceTarget(orderId: 2, lat: lat + 0.01, lng: lng, radiusMeters: 5000)], config);
    expect(tracker.watched.toSet(), {2});
  });
}
