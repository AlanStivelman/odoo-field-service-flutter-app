import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/key_value_store.dart';
import '../../../core/utils/json_utils.dart';
import '../../materials/data/catalog_repository.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/models/order.dart';
import '../models/outbox_op.dart';
import '../models/sync_models.dart';
import 'outbox_repository.dart';

/// Where the engine currently stands.
enum SyncPhase { idle, syncing, offline, error }

class SyncStatus {
  const SyncStatus({this.phase = SyncPhase.idle, this.lastSyncAt, this.lastError});
  final SyncPhase phase;
  final DateTime? lastSyncAt;
  final String? lastError;

  SyncStatus copyWith({SyncPhase? phase, DateTime? lastSyncAt, String? lastError, bool clearError = false}) => SyncStatus(
        phase: phase ?? this.phase,
        lastSyncAt: lastSyncAt ?? this.lastSyncAt,
        lastError: clearError ? null : (lastError ?? this.lastError),
      );
}

enum SyncNoticeKind { alreadyTaken, orderCreated, orderRemoved, issue }

/// One-off messages for the UI (snackbars).
class SyncNotice {
  const SyncNotice(this.kind, {this.orderId, this.message});
  final SyncNoticeKind kind;
  final int? orderId;
  final String? message;
}

class SyncReport {
  const SyncReport({this.pushed = 0, this.applied = 0, this.rejected = 0, this.error, this.offline = false, this.skipped = false});
  final int pushed;
  final int applied;
  final int rejected;
  final String? error;
  final bool offline;

  /// Nothing was done (another run was in progress or the user is signed out).
  final bool skipped;

  bool get ok => error == null && !offline;
}

typedef LocationGetter = Future<({double lat, double lng})?> Function();

/// Pushes the outbox and pulls server changes. UI-free so it also runs in the background task isolate.
///
/// One run: (1) push pending operations in order, in batches of at most [AppConfig.syncBatchSize], every request also
/// pulls changes; (2) when nothing was pending, one pull-only request. A run stops at the first connectivity loss; the
/// operations stay in the outbox and are retried (exponential backoff with jitter for server errors).
class SyncEngine {
  SyncEngine({
    required this.api,
    required this.db,
    required this.outbox,
    required this.orders,
    required this.catalog,
    required this.kv,
    required this.deviceId,
    this.location,
    this.isOnline,
    DateTime Function()? clock,
    this.maxBatchBytes = 6 * 1024 * 1024,
  }) : _clock = clock ?? DateTime.now;

  final ApiClient api;
  final AppDatabase db;
  final OutboxRepository outbox;
  final OrderRepository orders;
  final CatalogRepository catalog;
  final KeyValueStore kv;
  final String Function() deviceId;
  final LocationGetter? location;
  final bool Function()? isOnline;
  final DateTime Function() _clock;

  /// Upper bound for the encoded photo data of one request.
  final int maxBatchBytes;

  final _statusController = StreamController<SyncStatus>.broadcast();
  final _noticeController = StreamController<SyncNotice>.broadcast();
  SyncStatus _status = const SyncStatus();
  Future<SyncReport>? _running;
  bool _rerun = false;
  bool _forceCatalogNext = false;
  int _batchLimit = AppConfig.syncBatchSize;

  SyncStatus get status => _status;
  Stream<SyncStatus> get statusStream => _statusController.stream;
  Stream<SyncNotice> get notices => _noticeController.stream;
  bool get isRunning => _running != null;

  void _emit(SyncStatus s) {
    _status = s;
    if (!_statusController.isClosed) _statusController.add(s);
  }

  void dispose() {
    _statusController.close();
    _noticeController.close();
  }

  /// Loads the last sync time (for the status chip after a restart).
  Future<void> restoreStatus() async {
    final last = parseDate(await kv.get(KvKeys.lastSyncAt));
    _emit(_status.copyWith(lastSyncAt: last));
  }

  /// Runs a sync now. While one is running, the call joins it (and asks for one more pass if new work arrived).
  Future<SyncReport> run({bool includeCatalog = false, bool ignoreBackoff = false}) {
    if (includeCatalog) _forceCatalogNext = true;
    final current = _running;
    if (current != null) {
      _rerun = true;
      return current;
    }
    final future = _runLoop(ignoreBackoff: ignoreBackoff).whenComplete(() => _running = null);
    _running = future;
    return future;
  }

  Future<SyncReport> _runLoop({required bool ignoreBackoff}) async {
    var total = const SyncReport();
    var guard = 0;
    do {
      _rerun = false;
      final report = await _runOnce(ignoreBackoff: ignoreBackoff);
      total = SyncReport(
        pushed: total.pushed + report.pushed,
        applied: total.applied + report.applied,
        rejected: total.rejected + report.rejected,
        error: report.error,
        offline: report.offline,
        skipped: report.skipped,
      );
      if (!report.ok) break;
    } while (_rerun && ++guard < 5);
    return total;
  }

  Future<SyncReport> _runOnce({required bool ignoreBackoff}) async {
    if (isOnline != null && !isOnline!()) {
      _emit(_status.copyWith(phase: SyncPhase.offline));
      return const SyncReport(offline: true);
    }
    _emit(_status.copyWith(phase: SyncPhase.syncing, clearError: true));
    try {
      await outbox.recoverInterrupted();
      if (ignoreBackoff) await outbox.clearBackoff();
      var pushed = 0, applied = 0, rejected = 0;
      var pulledOnce = false;
      var iterations = 0;
      while (iterations++ < 500) {
        final batch = await outbox.nextBatch(limit: _batchLimit);
        if (batch.isEmpty && pulledOnce) break;
        final outcome = await _exchange(batch);
        pulledOnce = true;
        pushed += batch.length;
        applied += outcome.applied;
        rejected += outcome.rejected;
        if (batch.isEmpty) break;
        if (outcome.stop) break;
      }
      final now = _clock().toUtc();
      await kv.set(KvKeys.lastSyncAt, formatApiDate(now));
      await kv.set(KvKeys.lastSyncError, null);
      _emit(SyncStatus(phase: SyncPhase.idle, lastSyncAt: now));
      return SyncReport(pushed: pushed, applied: applied, rejected: rejected);
    } on ApiException catch (e) {
      if (e.isNetwork) {
        _emit(_status.copyWith(phase: SyncPhase.offline));
        return const SyncReport(offline: true);
      }
      final message = e.message.isEmpty ? e.code : e.message;
      await kv.set(KvKeys.lastSyncError, message);
      _emit(_status.copyWith(phase: SyncPhase.error, lastError: message));
      return SyncReport(error: message);
    } catch (e, st) {
      debugPrint('[sync] unexpected error: $e\n$st');
      await kv.set(KvKeys.lastSyncError, e.toString());
      _emit(_status.copyWith(phase: SyncPhase.error, lastError: e.toString()));
      return SyncReport(error: e.toString());
    }
  }

  // ------------------------------------------------------------------ one request

  Future<_Outcome> _exchange(List<OutboxOp> batch) async {
    // Turn the stored operations into wire operations (photos and signatures are read from their files).
    final wire = <Map<String, dynamic>>[];
    final sent = <OutboxOp>[];
    var bytes = 0;
    for (final op in batch) {
      final payload = await _wirePayload(op);
      if (payload == null) {
        await _rejectLocally(op, 'invalid_payload', 'The file of this operation is missing on the device.');
        continue;
      }
      final size = (payload['image_b64'] as String?)?.length ?? 0;
      if (sent.isNotEmpty && bytes + size > maxBatchBytes) break;
      bytes += size;
      sent.add(op);
      wire.add({
        'uuid': op.uuid,
        'type': op.type,
        'order_id': (op.orderId != null && op.orderId! > 0) ? op.orderId : null,
        'device_time': formatApiDate(op.deviceTime),
        'payload': payload,
      });
    }

    final cursor = await kv.get(KvKeys.cursor);
    final catalogCursor = await kv.get(KvKeys.catalogCursor);
    final lastCatalog = parseDate(await kv.get(KvKeys.lastCatalogSync));
    final now = _clock().toUtc();
    final includeCatalog = _forceCatalogNext ||
        catalogCursor == null ||
        lastCatalog == null ||
        now.difference(lastCatalog) > const Duration(minutes: 15);
    final position = await location?.call();

    final body = <String, dynamic>{
      'device_id': deviceId(),
      'cursor': cursor,
      'catalog_cursor': catalogCursor,
      'include_catalog': includeCatalog,
      if (position != null) 'location': {'lat': position.lat, 'lng': position.lng},
      'ops': wire,
    };

    if (sent.isNotEmpty) await outbox.markSending(sent.map((o) => o.uuid));
    final SyncResponse response;
    try {
      response = await api.sync(body);
    } on ApiException catch (e) {
      if (sent.isNotEmpty) await _handleRequestFailure(sent, e);
      if (e.isNetwork) rethrow; // stop at connectivity loss
      if (e.statusCode == 400 || e.statusCode == 413) {
        if (sent.length > 1) {
          _batchLimit = 1; // find the offending operation by sending one at a time
          return const _Outcome(stop: false);
        }
        if (sent.length == 1) {
          await outbox.markRejected(sent.first.uuid, code: e.code, message: e.message);
          await _afterRejected(sent.first);
          _batchLimit = AppConfig.syncBatchSize;
          return const _Outcome(rejected: 1);
        }
      }
      rethrow;
    }
    if (_batchLimit != AppConfig.syncBatchSize && sent.length <= 1) _batchLimit = AppConfig.syncBatchSize;
    _forceCatalogNext = false;

    final outcome = await _applyResponse(sent, response, includeCatalog: includeCatalog);
    return outcome;
  }

  Future<void> _handleRequestFailure(List<OutboxOp> sent, ApiException e) async {
    final uuids = sent.map((o) => o.uuid);
    if (e.isNetwork) {
      await outbox.markPending(uuids); // connectivity loss does not count as an attempt
    } else if (e.isUnauthorized) {
      await outbox.markPending(uuids);
    } else if (e.statusCode == 400 || e.statusCode == 413) {
      await outbox.markPending(uuids);
    } else {
      await outbox.markRetryLater(uuids, error: e.message.isEmpty ? e.code : e.message);
    }
  }

  Future<Map<String, dynamic>?> _wirePayload(OutboxOp op) async {
    final payload = Map<String, dynamic>.from(op.payload);
    if (op.type == OpType.photoAdd || op.type == OpType.signatureSet) {
      final path = asStringOrNull(payload.remove('file'));
      if (path == null) return payload.containsKey('image_b64') ? payload : null;
      final file = File(path);
      if (!await file.exists()) return null;
      payload['image_b64'] = base64Encode(await file.readAsBytes());
    }
    return payload;
  }

  Future<void> _rejectLocally(OutboxOp op, String code, String message) async {
    await outbox.markRejected(op.uuid, code: code, message: message);
    await _afterRejected(op);
  }

  // ------------------------------------------------------------------ applying the answer

  Future<_Outcome> _applyResponse(List<OutboxOp> sent, SyncResponse r, {required bool includeCatalog}) async {
    var applied = 0, rejected = 0;
    final refetch = <int>{};
    final byUuid = {for (final res in r.results) res.uuid: res};
    final returnedIds = r.orders.map((o) => asInt(o['id'])).toSet();

    // 1. Results of my operations (they leave the outbox before the orders are merged).
    for (final op in sent) {
      final res = byUuid[op.uuid];
      if (res == null) {
        // The server did not answer this operation: try again later (counts as an attempt, so it cannot loop forever).
        await outbox.markRetryLater([op.uuid], error: 'No result returned by the server');
        continue;
      }
      if (res.isSuccess) {
        applied++;
        await outbox.remove(op.uuid);
        await _onApplied(op, res, refetch);
      } else if (res.code == 'already_taken' && op.type == OpType.claim) {
        rejected++;
        await outbox.remove(op.uuid);
        await orders.dropOffer(op.orderId!);
        _noticeController.add(SyncNotice(SyncNoticeKind.alreadyTaken, orderId: op.orderId, message: res.message));
      } else {
        rejected++;
        await outbox.markRejected(op.uuid, code: res.code ?? res.status, message: res.message, conflict: res.isConflict);
        await _afterRejected(op);
        if (op.orderId != null && op.orderId! > 0) refetch.add(op.orderId!);
        _noticeController.add(SyncNotice(SyncNoticeKind.issue, orderId: op.orderId, message: res.message ?? res.code));
      }
    }

    // 2. Orders changed on the server.
    for (final o in r.orders) {
      await orders.mergeServerOrder(o);
    }
    if (r.removedOrderIds.isNotEmpty) {
      await orders.removeOrders(r.removedOrderIds);
      for (final id in r.removedOrderIds) {
        _noticeController.add(SyncNotice(SyncNoticeKind.orderRemoved, orderId: id));
      }
    }
    // 3. Open offers (the whole list is recomputed by the server on every call).
    await orders.mergeOffers(r.offers);

    // 4. Catalog, van stock, cursors.
    if (r.catalog != null) {
      await catalog.applyDelta(r.catalog!);
      if (r.catalog!.cursor != null) await kv.set(KvKeys.catalogCursor, r.catalog!.cursor);
      await kv.set(KvKeys.lastCatalogSync, formatApiDate(_clock()));
    } else if (includeCatalog) {
      await kv.set(KvKeys.lastCatalogSync, formatApiDate(_clock()));
    }
    if (r.vanStock != null) await catalog.applyVanStock(r.vanStock!);
    if (r.cursor != null) await kv.set(KvKeys.cursor, r.cursor);
    if (r.serverTime != null) await kv.set(KvKeys.lastServerTime, formatApiDate(r.serverTime!));

    // 5. Orders touched by my operations that the server did not send back: fetch them.
    for (final id in refetch.difference(returnedIds)) {
      await refreshOrder(id);
    }
    return _Outcome(applied: applied, rejected: rejected);
  }

  Future<void> _onApplied(OutboxOp op, OpResult res, Set<int> refetch) async {
    final orderId = op.orderId;
    switch (op.type) {
      case OpType.transition:
        await orders.acknowledgeEvent(op.uuid);
        if (orderId != null) refetch.add(orderId);
      case OpType.claim:
        if (orderId != null) {
          await orders.clearClaimPending(orderId);
          refetch.add(orderId);
        }
      case OpType.photoAdd:
        await orders.setPhotoState(asString(op.payload['photo_uuid']), UploadState.uploaded);
      case OpType.signatureSet:
        if (orderId != null) await orders.setSignatureState(orderId, UploadState.uploaded);
      case OpType.orderCreate:
        final real = asIntOrNull(res.data['order_id']) ?? res.orderId;
        if (orderId != null && real != null) {
          await orders.replaceTempOrder(orderId, real);
          refetch.add(real);
          _noticeController.add(SyncNotice(SyncNoticeKind.orderCreated, orderId: real));
        }
      case OpType.invoice:
        if (orderId != null) await orders.applyInvoiceResult(orderId, res.data);
      default:
        break;
    }
  }

  /// A rejected / conflicting operation no longer counts for the optimistic state.
  Future<void> _afterRejected(OutboxOp op) async {
    final orderId = op.orderId;
    if (op.type == OpType.photoAdd) {
      await orders.setPhotoState(asString(op.payload['photo_uuid']), UploadState.failed);
    }
    if (op.type == OpType.signatureSet && orderId != null) {
      await orders.setSignatureState(orderId, UploadState.failed);
    }
    if (op.type == OpType.claim && orderId != null) await orders.clearClaimPending(orderId);
    if (orderId != null && orderId > 0) await orders.recomputeState(orderId);
  }

  /// Fetches one order and merges it (used after rejections, discards and to catch up). Never throws.
  Future<void> refreshOrder(int id) async {
    if (id <= 0) return;
    try {
      final json = await api.order(id);
      await orders.mergeServerOrder(json);
    } on ApiException catch (e) {
      if (e.isNotFound || e.isForbidden) await orders.removeOrders([id]);
    } catch (e) {
      debugPrint('[sync] refresh order $id failed: $e');
    }
  }

  // ------------------------------------------------------------------ user decisions on issues

  /// "Discard" in Sync issues: forget the operation and restore the server's version of the order.
  Future<void> discard(OutboxOp op) async {
    await outbox.remove(op.uuid);
    if (op.type == OpType.photoAdd) {
      final path = asStringOrNull(op.payload['file']);
      await orders.setPhotoState(asString(op.payload['photo_uuid']), UploadState.failed);
      if (path != null) {
        try {
          File(path).deleteSync();
        } catch (_) {}
      }
    }
    final id = op.orderId;
    if (id != null && id > 0) {
      await orders.recomputeState(id);
      await refreshOrder(id);
    } else if (id != null && op.type == OpType.orderCreate) {
      await orders.deleteOrderData(id);
    }
  }

  /// "Retry" in Sync issues.
  Future<void> retry(OutboxOp op) async {
    await outbox.retry(op.uuid);
    if (op.type == OpType.photoAdd) {
      await orders.setPhotoState(asString(op.payload['photo_uuid']), UploadState.pending);
    }
    if (op.type == OpType.signatureSet && op.orderId != null) {
      await orders.setSignatureState(op.orderId!, UploadState.pending);
    }
    if (op.orderId != null) await orders.recomputeState(op.orderId!);
  }
}

class _Outcome {
  const _Outcome({this.applied = 0, this.rejected = 0, this.stop = false});
  final int applied;
  final int rejected;
  final bool stop;
}
