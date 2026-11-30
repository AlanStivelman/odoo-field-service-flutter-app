import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/db/app_database.dart';
import '../models/outbox_op.dart';

/// Reads and writes the outbox table. Every user action creates one row here (inside the same database
/// transaction as its local effect), the sync engine pushes the rows in `seq` order.
class OutboxRepository {
  OutboxRepository(this._db, {DateTime Function()? clock, Uuid? uuid})
      : _clock = clock ?? DateTime.now,
        _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final DateTime Function() _clock;
  final Uuid _uuid;

  /// Adds an operation. Call it inside the transaction that applies the local effect.
  Future<OutboxOp> enqueue({
    required String type,
    required int? orderId,
    required Map<String, dynamic> payload,
    DateTime? deviceTime,
    String? uuid,
  }) async {
    final now = _clock().toUtc();
    final id = uuid ?? _uuid.v4();
    final seq = await _db.into(_db.outboxOps).insert(OutboxOpsCompanion.insert(
          uuid: id,
          type: type,
          orderId: Value(orderId),
          payload: jsonEncode(payload),
          deviceTime: (deviceTime ?? now).toUtc(),
          createdAt: now,
        ));
    final row = await (_db.select(_db.outboxOps)..where((t) => t.seq.equals(seq))).getSingle();
    return OutboxOp.fromRow(row);
  }

  // ------------------------------------------------------------------ reads

  Stream<int> watchInFlightCount() {
    final count = _db.outboxOps.seq.count();
    final query = _db.selectOnly(_db.outboxOps)
      ..addColumns([count])
      ..where(_db.outboxOps.status.isIn([OutboxStatus.pending.name, OutboxStatus.sending.name]));
    return query.map((r) => r.read(count) ?? 0).watchSingle();
  }

  Future<int> inFlightCount() async {
    final count = _db.outboxOps.seq.count();
    final query = _db.selectOnly(_db.outboxOps)
      ..addColumns([count])
      ..where(_db.outboxOps.status.isIn([OutboxStatus.pending.name, OutboxStatus.sending.name]));
    return (await query.map((r) => r.read(count) ?? 0).getSingle());
  }

  /// Everything the outbox still holds that the user may care about (pending, sending, rejected, conflict).
  Future<int> unresolvedCount() async {
    final count = _db.outboxOps.seq.count();
    final query = _db.selectOnly(_db.outboxOps)..addColumns([count]);
    return (await query.map((r) => r.read(count) ?? 0).getSingle());
  }

  /// Ids of orders that have operations waiting for the server (for the "not synced yet" marker on cards).
  Stream<Set<int>> watchPendingOrderIds() => (_db.select(_db.outboxOps)
        ..where((t) => t.status.isIn([OutboxStatus.pending.name, OutboxStatus.sending.name, OutboxStatus.rejected.name, OutboxStatus.conflict.name])))
      .watch()
      .map((rows) => {for (final r in rows) if (r.orderId != null) r.orderId!});

  Stream<int> watchIssueCount() {
    final count = _db.outboxOps.seq.count();
    final query = _db.selectOnly(_db.outboxOps)
      ..addColumns([count])
      ..where(_db.outboxOps.status.isIn([OutboxStatus.rejected.name, OutboxStatus.conflict.name]));
    return query.map((r) => r.read(count) ?? 0).watchSingle();
  }

  Stream<List<OutboxOp>> watchIssues() => (_db.select(_db.outboxOps)
        ..where((t) => t.status.isIn([OutboxStatus.rejected.name, OutboxStatus.conflict.name]))
        ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
      .watch()
      .map((rows) => rows.map(OutboxOp.fromRow).toList());

  Stream<List<OutboxOp>> watchForOrder(int orderId) => (_db.select(_db.outboxOps)
        ..where((t) => t.orderId.equals(orderId))
        ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
      .watch()
      .map((rows) => rows.map(OutboxOp.fromRow).toList());

  /// Operations of an order that the server has not finished with (anything in the table).
  Future<List<OutboxOp>> unresolvedForOrder(int orderId) async {
    final rows = await (_db.select(_db.outboxOps)
          ..where((t) => t.orderId.equals(orderId))
          ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
        .get();
    return rows.map(OutboxOp.fromRow).toList();
  }

  Future<List<OutboxOp>> all() async {
    final rows = await (_db.select(_db.outboxOps)..orderBy([(t) => OrderingTerm.asc(t.seq)])).get();
    return rows.map(OutboxOp.fromRow).toList();
  }

  Future<OutboxOp?> byUuid(String uuid) async {
    final row = await (_db.select(_db.outboxOps)..where((t) => t.uuid.equals(uuid))).getSingleOrNull();
    return row == null ? null : OutboxOp.fromRow(row);
  }

  /// The next operations to send, oldest first. Operations whose retry time has not come are skipped; the
  /// list stops after an `order_create` (later operations of that order need the new server id first).
  /// Ordering is strict: if the oldest pending operation is not due yet, nothing is sent.
  Future<List<OutboxOp>> nextBatch({int limit = AppConfig.syncBatchSize}) async {
    final now = _clock().toUtc();
    final rows = await (_db.select(_db.outboxOps)
          ..where((t) => t.status.equals(OutboxStatus.pending.name))
          ..orderBy([(t) => OrderingTerm.asc(t.seq)])
          ..limit(limit * 2))
        .get();
    final batch = <OutboxOp>[];
    for (final row in rows) {
      final op = OutboxOp.fromRow(row);
      final due = op.nextAttemptAt == null || !op.nextAttemptAt!.isAfter(now);
      if (!due) break; // keep the order: do not skip ahead of an op that waits for its retry time
      batch.add(op);
      if (op.type == OpType.orderCreate || batch.length >= limit) break;
    }
    return batch;
  }

  /// When the earliest waiting operation becomes due (null when nothing waits).
  Future<DateTime?> earliestRetryTime() async {
    final row = await (_db.select(_db.outboxOps)
          ..where((t) => t.status.equals(OutboxStatus.pending.name))
          ..orderBy([(t) => OrderingTerm.asc(t.seq)])
          ..limit(1))
        .getSingleOrNull();
    if (row == null) return null;
    return row.nextAttemptAt?.toUtc() ?? _clock().toUtc();
  }

  // ------------------------------------------------------------------ state changes

  Future<void> markSending(Iterable<String> uuids) async {
    await (_db.update(_db.outboxOps)..where((t) => t.uuid.isIn(uuids))).write(OutboxOpsCompanion(
      status: Value(OutboxStatus.sending.name),
    ));
  }

  /// A network or server failure: back to pending with exponential backoff and jitter.
  Future<void> markRetryLater(Iterable<String> uuids, {String? error, math.Random? random}) async {
    final now = _clock().toUtc();
    for (final uuid in uuids) {
      final row = await (_db.select(_db.outboxOps)..where((t) => t.uuid.equals(uuid))).getSingleOrNull();
      if (row == null) continue;
      final attempts = row.attempts + 1;
      if (attempts >= AppConfig.syncMaxAttempts) {
        await (_db.update(_db.outboxOps)..where((t) => t.uuid.equals(uuid))).write(OutboxOpsCompanion(
          status: Value(OutboxStatus.rejected.name),
          attempts: Value(attempts),
          lastError: Value(error),
          lastCode: const Value('too_many_attempts'),
        ));
        continue;
      }
      await (_db.update(_db.outboxOps)..where((t) => t.uuid.equals(uuid))).write(OutboxOpsCompanion(
        status: Value(OutboxStatus.pending.name),
        attempts: Value(attempts),
        lastError: Value(error),
        nextAttemptAt: Value(now.add(backoff(attempts, random: random))),
      ));
    }
  }

  /// Sets back to pending without counting an attempt (e.g. the request never left the device).
  Future<void> markPending(Iterable<String> uuids) async {
    await (_db.update(_db.outboxOps)..where((t) => t.uuid.isIn(uuids) & t.status.equals(OutboxStatus.sending.name)))
        .write(OutboxOpsCompanion(status: Value(OutboxStatus.pending.name)));
  }

  Future<void> markRejected(String uuid, {String? code, String? message, bool conflict = false}) async {
    await (_db.update(_db.outboxOps)..where((t) => t.uuid.equals(uuid))).write(OutboxOpsCompanion(
      status: Value((conflict ? OutboxStatus.conflict : OutboxStatus.rejected).name),
      lastCode: Value(code),
      lastError: Value(message),
    ));
  }

  /// The server applied (or already knew) the operation: it leaves the outbox.
  Future<void> remove(String uuid) => (_db.delete(_db.outboxOps)..where((t) => t.uuid.equals(uuid))).go();

  /// "Retry" in the sync issues screen.
  Future<void> retry(String uuid) async {
    await (_db.update(_db.outboxOps)..where((t) => t.uuid.equals(uuid))).write(const OutboxOpsCompanion(
      status: Value('pending'),
      attempts: Value(0),
      nextAttemptAt: Value(null),
      lastError: Value(null),
      lastCode: Value(null),
    ));
  }

  /// Sets every parked operation back to pending (after the user signed in again, for instance).
  Future<void> retryAllIssues() async {
    await (_db.update(_db.outboxOps)..where((t) => t.status.isIn([OutboxStatus.rejected.name, OutboxStatus.conflict.name])))
        .write(const OutboxOpsCompanion(
      status: Value('pending'),
      attempts: Value(0),
      nextAttemptAt: Value(null),
      lastError: Value(null),
      lastCode: Value(null),
    ));
  }

  /// Makes the operations due immediately (manual "sync now" ignores backoff).
  Future<void> clearBackoff() async {
    await (_db.update(_db.outboxOps)..where((t) => t.status.equals(OutboxStatus.pending.name)))
        .write(const OutboxOpsCompanion(nextAttemptAt: Value(null)));
  }

  /// Rewrites the order id of waiting operations (after the server confirmed an offline-created order).
  Future<void> remapOrderId(int from, int to) async {
    await (_db.update(_db.outboxOps)..where((t) => t.orderId.equals(from))).write(OutboxOpsCompanion(orderId: Value(to)));
  }

  /// Anything stuck in `sending` (the app was killed mid-request) goes back to pending. The server never applies a uuid
  /// twice, so re-sending is safe.
  Future<void> recoverInterrupted() async {
    await (_db.update(_db.outboxOps)..where((t) => t.status.equals(OutboxStatus.sending.name)))
        .write(OutboxOpsCompanion(status: Value(OutboxStatus.pending.name)));
  }

  Future<void> deleteAll() => _db.delete(_db.outboxOps).go();

  /// Exponential backoff with jitter: base * 2^(attempt-1), capped, then 50-100 % of it.
  static Duration backoff(int attempt, {math.Random? random}) {
    final rnd = random ?? math.Random();
    final exp = math.min(attempt - 1, 20);
    final raw = AppConfig.syncBackoffBase.inMilliseconds * math.pow(2, exp);
    final capped = math.min(raw, AppConfig.syncBackoffMax.inMilliseconds.toDouble());
    return Duration(milliseconds: (capped * (0.5 + rnd.nextDouble() * 0.5)).round());
  }
}
