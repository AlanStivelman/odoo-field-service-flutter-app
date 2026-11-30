import '../../../core/utils/geo.dart';
import '../../session/models/remote_config.dart';

/// One GPS fix (platform independent, so the logic below is unit-testable).
class Fix {
  const Fix({
    required this.lat,
    required this.lng,
    this.accuracy,
    this.speed,
    this.heading,
    this.altitude,
    required this.time,
  });

  final double lat;
  final double lng;
  final double? accuracy;

  /// Metres per second.
  final double? speed;
  final double? heading;
  final double? altitude;
  final DateTime time;
}

/// Decides whether tracking should run and when a fix becomes a stored point. Pure logic, driven by
/// `config.tracking` from Odoo.
class TrackingPolicy {
  const TrackingPolicy(this.config);

  final TrackingConfig config;

  /// Speed above which the technician counts as moving (about 3.6 km/h).
  static const double movingSpeed = 1.0;

  /// True when the location stream must be active.
  bool shouldRun({required bool hasActiveJob, required DateTime now}) {
    switch (config.mode) {
      case TrackingMode.off:
        return false;
      case TrackingMode.onJob:
        return hasActiveJob;
      case TrackingMode.onShift:
        return config.isWithinWorkHours(now) || hasActiveJob;
    }
  }

  bool isLowBattery({int? batteryPercent, bool charging = false}) =>
      !charging && batteryPercent != null && batteryPercent >= 0 && batteryPercent <= config.lowBatteryPercent;

  /// Moving when the OS reports a speed, or when the position changed more than the distance filter since the
  /// previous stored point.
  bool isMoving(Fix fix, Fix? previous) {
    final speed = fix.speed;
    if (speed != null && speed >= movingSpeed) return true;
    if (previous == null) return false;
    final moved = distanceMeters(previous.lat, previous.lng, fix.lat, fix.lng);
    return moved >= (config.distanceFilterMeters <= 0 ? 25 : config.distanceFilterMeters) && speed == null;
  }

  Duration intervalFor({required bool moving, int? batteryPercent, bool charging = false}) {
    var seconds = moving ? config.intervalMovingSeconds : config.intervalIdleSeconds;
    if (isLowBattery(batteryPercent: batteryPercent, charging: charging)) seconds *= 2; // low-battery mode: half the frequency
    return Duration(seconds: seconds);
  }

  /// True when [fix] must be stored as a tracking point.
  bool shouldRecord({Fix? last, required Fix fix, int? batteryPercent, bool charging = false}) {
    if (last == null) return true;
    final moving = isMoving(fix, last);
    final interval = intervalFor(moving: moving, batteryPercent: batteryPercent, charging: charging);
    // A tolerance of one second: location callbacks never arrive exactly on the second.
    return fix.time.difference(last.time) + const Duration(seconds: 1) >= interval;
  }
}
