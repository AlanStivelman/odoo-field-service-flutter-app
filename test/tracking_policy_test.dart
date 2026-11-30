import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/features/session/models/remote_config.dart';
import 'package:taqnix_fsm_app/features/tracking/domain/tracking_policy.dart';

void main() {
  final t0 = DateTime.utc(2026, 10, 26, 9);
  Fix fix(double lat, DateTime t, {double? speed}) => Fix(lat: lat, lng: 55.27, time: t, speed: speed);

  group('when tracking runs', () {
    test('off never runs', () {
      const p = TrackingPolicy(TrackingConfig(mode: TrackingMode.off));
      expect(p.shouldRun(hasActiveJob: true, now: DateTime(2026, 10, 26, 10)), isFalse);
    });

    test('on_job runs only with an active job', () {
      const p = TrackingPolicy(TrackingConfig(mode: TrackingMode.onJob));
      expect(p.shouldRun(hasActiveJob: false, now: DateTime(2026, 10, 26, 10)), isFalse);
      expect(p.shouldRun(hasActiveJob: true, now: DateTime(2026, 10, 26, 3)), isTrue);
    });

    test('on_shift runs in work hours, and outside them only with an active job', () {
      const p = TrackingPolicy(TrackingConfig(mode: TrackingMode.onShift, workStart: 7, workEnd: 19.5));
      expect(p.shouldRun(hasActiveJob: false, now: DateTime(2026, 10, 26, 8, 30)), isTrue);
      expect(p.shouldRun(hasActiveJob: false, now: DateTime(2026, 10, 26, 19, 29)), isTrue);
      expect(p.shouldRun(hasActiveJob: false, now: DateTime(2026, 10, 26, 19, 30)), isFalse);
      expect(p.shouldRun(hasActiveJob: false, now: DateTime(2026, 10, 26, 6, 59)), isFalse);
      expect(p.shouldRun(hasActiveJob: true, now: DateTime(2026, 10, 26, 22)), isTrue);
    });

    test('overnight shifts', () {
      const c = TrackingConfig(mode: TrackingMode.onShift, workStart: 22, workEnd: 6);
      expect(c.isWithinWorkHours(DateTime(2026, 10, 26, 23)), isTrue);
      expect(c.isWithinWorkHours(DateTime(2026, 10, 26, 5)), isTrue);
      expect(c.isWithinWorkHours(DateTime(2026, 10, 26, 12)), isFalse);
    });
  });

  group('adaptive interval', () {
    const p = TrackingPolicy(TrackingConfig(intervalMovingSeconds: 30, intervalIdleSeconds: 300, lowBatteryPercent: 20, distanceFilterMeters: 25));

    test('moving uses the short interval, still the long one', () {
      expect(p.intervalFor(moving: true), const Duration(seconds: 30));
      expect(p.intervalFor(moving: false), const Duration(seconds: 300));
    });

    test('low battery halves the frequency (doubles the interval) unless charging', () {
      expect(p.intervalFor(moving: true, batteryPercent: 15), const Duration(seconds: 60));
      expect(p.intervalFor(moving: true, batteryPercent: 15, charging: true), const Duration(seconds: 30));
      expect(p.intervalFor(moving: true, batteryPercent: 80), const Duration(seconds: 30));
    });

    test('speed or distance means moving', () {
      expect(p.isMoving(fix(25.2, t0, speed: 5), null), isTrue);
      expect(p.isMoving(fix(25.2, t0, speed: 0.1), fix(25.2, t0)), isFalse);
      expect(p.isMoving(Fix(lat: 25.2005, lng: 55.27, time: t0), fix(25.2, t0)), isTrue, reason: '55 m without a speed reading');
    });

    test('points are stored when the interval has passed', () {
      final last = fix(25.2, t0, speed: 0);
      expect(p.shouldRecord(fix: fix(25.2, t0), last: null), isTrue);
      expect(p.shouldRecord(last: last, fix: fix(25.2, t0.add(const Duration(seconds: 120)), speed: 0)), isFalse, reason: 'still: 300 s');
      expect(p.shouldRecord(last: last, fix: fix(25.2, t0.add(const Duration(seconds: 301)), speed: 0)), isTrue);
      expect(p.shouldRecord(last: last, fix: fix(25.2, t0.add(const Duration(seconds: 20)), speed: 6)), isFalse);
      expect(p.shouldRecord(last: last, fix: fix(25.2, t0.add(const Duration(seconds: 31)), speed: 6)), isTrue, reason: 'moving: 30 s');
      expect(p.shouldRecord(last: last, fix: fix(25.2, t0.add(const Duration(seconds: 31)), speed: 6), batteryPercent: 10), isFalse, reason: 'low battery: 60 s');
    });
  });
}
