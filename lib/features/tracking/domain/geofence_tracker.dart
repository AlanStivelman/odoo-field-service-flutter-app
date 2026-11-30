import '../../session/models/remote_config.dart';
import 'geofence_detector.dart';
import 'tracking_policy.dart';

/// A job site to watch.
class GeofenceTarget {
  const GeofenceTarget({required this.orderId, required this.lat, required this.lng, this.radiusMeters});
  final int orderId;
  final double lat;
  final double lng;

  /// Per-order radius from the server (`geofence_radius_m`); the global one is used when null.
  final int? radiusMeters;
}

/// Runs one [GeofenceDetector] per en-route order and reports arrivals.
class GeofenceTracker {
  GeofenceTracker();

  final Map<int, GeofenceDetector> _detectors = {};

  /// Orders currently watched.
  Iterable<int> get watched => _detectors.keys;

  /// Replaces the watched orders (detectors of orders still watched keep their dwell state).
  void setTargets(Iterable<GeofenceTarget> targets, GeofenceConfig config) {
    final ids = targets.map((t) => t.orderId).toSet();
    _detectors.removeWhere((id, _) => !ids.contains(id));
    for (final t in targets) {
      final radius = (t.radiusMeters ?? config.radiusMeters).toDouble();
      final existing = _detectors[t.orderId];
      if (existing == null || existing.targetLat != t.lat || existing.targetLng != t.lng || existing.radiusMeters != radius) {
        _detectors[t.orderId] = GeofenceDetector(
          targetLat: t.lat,
          targetLng: t.lng,
          radiusMeters: radius,
          dwell: Duration(seconds: config.dwellSeconds),
        );
      }
    }
  }

  /// Feeds a fix; returns the ids of orders whose arrival is confirmed by it.
  List<int> onFix(Fix fix) {
    final arrived = <int>[];
    _detectors.forEach((id, d) {
      if (d.update(lat: fix.lat, lng: fix.lng, accuracy: fix.accuracy, at: fix.time)) arrived.add(id);
    });
    return arrived;
  }

  /// Completes dwell times without new fixes.
  List<int> tick(DateTime now) {
    final arrived = <int>[];
    _detectors.forEach((id, d) {
      if (d.tick(now)) arrived.add(id);
    });
    return arrived;
  }

  void clear() => _detectors.clear();
}
