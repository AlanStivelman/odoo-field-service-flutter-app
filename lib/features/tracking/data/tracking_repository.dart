import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/db/app_database.dart';
import '../../../core/utils/json_utils.dart';

/// A point waiting to be sent (`POST /tracking/batch`).
class TrackingPoint {
  const TrackingPoint({
    required this.seq,
    required this.uuid,
    required this.lat,
    required this.lng,
    this.accuracy,
    this.speed,
    this.heading,
    this.altitude,
    this.battery,
    this.charging = false,
    this.network = 'unknown',
    this.orderId,
    this.moving = false,
    required this.recordedAt,
  });

  final int seq;
  final String uuid;
  final double lat;
  final double lng;
  final double? accuracy;
  final double? speed;
  final double? heading;
  final double? altitude;
  final int? battery;
  final bool charging;
  final String network;
  final int? orderId;
  final bool moving;
  final DateTime recordedAt;

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'lat': lat,
        'lng': lng,
        'accuracy': accuracy,
        'speed': speed,
        'heading': heading,
        'altitude': altitude,
        'battery': battery,
        'charging': charging,
        'network': network,
        'order_id': orderId,
        'moving': moving,
        'recorded_at': formatApiDate(recordedAt),
      };
}

/// The offline queue of GPS points: written by the tracking service, flushed in batches, capped in size.
class TrackingRepository {
  TrackingRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  /// Stores a point and trims the queue to [cap] (oldest first).
  Future<void> add({
    required double lat,
    required double lng,
    double? accuracy,
    double? speed,
    double? heading,
    double? altitude,
    int? battery,
    bool charging = false,
    String network = 'unknown',
    int? orderId,
    bool moving = false,
    required DateTime recordedAt,
    int cap = AppConfig.trackingQueueCap,
  }) async {
    await _db.into(_db.trackingPoints).insert(TrackingPointsCompanion.insert(
          uuid: _uuid.v4(),
          lat: lat,
          lng: lng,
          accuracy: Value(accuracy),
          speed: Value(speed),
          heading: Value(heading),
          altitude: Value(altitude),
          battery: Value(battery),
          charging: Value(charging),
          network: Value(network),
          orderId: Value(orderId),
          moving: Value(moving),
          recordedAt: recordedAt.toUtc(),
        ));
    await trim(cap);
  }

  /// Deletes the oldest points beyond [cap].
  Future<void> trim(int cap) async {
    final total = await count();
    if (total <= cap) return;
    final excess = total - cap;
    await _db.customStatement(
      'DELETE FROM tracking_points WHERE seq IN (SELECT seq FROM tracking_points ORDER BY seq ASC LIMIT ?)',
      [excess],
    );
  }

  Future<int> count() async {
    final c = _db.trackingPoints.seq.count();
    final q = _db.selectOnly(_db.trackingPoints)..addColumns([c]);
    return q.map((r) => r.read(c) ?? 0).getSingle();
  }

  Stream<int> watchCount() {
    final c = _db.trackingPoints.seq.count();
    final q = _db.selectOnly(_db.trackingPoints)..addColumns([c]);
    return q.map((r) => r.read(c) ?? 0).watchSingle();
  }

  /// Oldest points first.
  Future<List<TrackingPoint>> nextBatch(int size) async {
    final rows = await (_db.select(_db.trackingPoints)
          ..orderBy([(t) => OrderingTerm.asc(t.seq)])
          ..limit(size))
        .get();
    return rows
        .map((r) => TrackingPoint(
              seq: r.seq,
              uuid: r.uuid,
              lat: r.lat,
              lng: r.lng,
              accuracy: r.accuracy,
              speed: r.speed,
              heading: r.heading,
              altitude: r.altitude,
              battery: r.battery,
              charging: r.charging,
              network: r.network,
              orderId: r.orderId,
              moving: r.moving,
              recordedAt: r.recordedAt.toUtc(),
            ))
        .toList();
  }

  /// Removes points the server acknowledged.
  Future<void> delete(Iterable<int> seqs) => (_db.delete(_db.trackingPoints)..where((t) => t.seq.isIn(seqs))).go();

  Future<void> clear() => _db.delete(_db.trackingPoints).go();
}
