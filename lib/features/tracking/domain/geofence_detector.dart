import '../../../core/utils/geo.dart';

/// Detects the arrival of the technician at a job site, fully offline.
///
/// A fix inside the radius starts the dwell timer; leaving the radius resets it. Arrival is reported once, after
/// the technician stayed inside for [dwell] (the dwell also completes without new fixes: call [tick] from a
/// timer, because a stationary phone sends no updates).
class GeofenceDetector {
  GeofenceDetector({
    required this.targetLat,
    required this.targetLng,
    required this.radiusMeters,
    this.dwell = Duration.zero,
    this.maxAccuracyMeters = 150,
  });

  final double targetLat;
  final double targetLng;
  final double radiusMeters;
  final Duration dwell;

  /// Fixes less accurate than this are ignored (indoor / cold-start fixes would trigger false arrivals).
  final double maxAccuracyMeters;

  DateTime? _insideSince;
  bool _inside = false;
  bool _fired = false;

  bool get isInside => _inside;
  bool get hasFired => _fired;
  DateTime? get insideSince => _insideSince;

  /// Feeds a fix. Returns true exactly once, when the arrival is confirmed.
  bool update({required double lat, required double lng, double? accuracy, required DateTime at}) {
    if (accuracy != null && accuracy > maxAccuracyMeters) return false;
    final distance = distanceMeters(lat, lng, targetLat, targetLng);
    if (distance <= radiusMeters) {
      if (!_inside) {
        _inside = true;
        _insideSince = at;
      }
      return _checkDwell(at);
    }
    _inside = false;
    _insideSince = null;
    _fired = false; // may fire again after leaving and coming back
    return false;
  }

  /// Completes the dwell time when no new fix arrived. Returns true exactly once.
  bool tick(DateTime now) => _inside ? _checkDwell(now) : false;

  bool _checkDwell(DateTime now) {
    if (_fired || !_inside || _insideSince == null) return false;
    if (now.difference(_insideSince!) >= dwell) {
      _fired = true;
      return true;
    }
    return false;
  }

  void reset() {
    _insideSince = null;
    _inside = false;
    _fired = false;
  }
}
