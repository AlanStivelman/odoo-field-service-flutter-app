import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/constants/app_config.dart';
import '../../../core/db/key_value_store.dart';
import '../../../core/utils/json_utils.dart';
import '../../sync/models/sync_models.dart';
import 'tracking_repository.dart';

class FlushResult {
  const FlushResult({this.sent = 0, this.remaining = 0, this.error, this.offline = false, this.lastAnswer});
  final int sent;
  final int remaining;
  final String? error;
  final bool offline;

  /// The answer of the last accepted batch (carries the server geofence hint).
  final TrackingBatchResult? lastAnswer;

  bool get ok => error == null && !offline;
}

/// Sends the queued points to `POST /tracking/batch` in batches and deletes them once the server acknowledged them.
class TrackingUploader {
  TrackingUploader({required this.api, required this.repo, required this.kv});

  final ApiClient api;
  final TrackingRepository repo;
  final KeyValueStore kv;
  bool _flushing = false;

  bool get isFlushing => _flushing;

  /// Sends everything that is queued (at most [maxBatches] batches per call). Never throws.
  Future<FlushResult> flush({int batchSize = AppConfig.defaultTrackingBatchSize, int maxBatches = 20}) async {
    if (_flushing) return FlushResult(remaining: await repo.count());
    _flushing = true;
    var sent = 0;
    TrackingBatchResult? last;
    try {
      final size = batchSize.clamp(1, 500);
      for (var i = 0; i < maxBatches; i++) {
        final batch = await repo.nextBatch(size);
        if (batch.isEmpty) break;
        try {
          last = await api.trackingBatch(batch.map((p) => p.toJson()).toList());
          await repo.delete(batch.map((p) => p.seq));
          sent += batch.length;
          await kv.set(KvKeys.trackingLastSend, formatApiDate(DateTime.now()));
          await kv.set(KvKeys.trackingLastError, null);
        } on ApiException catch (e) {
          if (e.isNetwork) return FlushResult(sent: sent, remaining: await repo.count(), offline: true, lastAnswer: last);
          if (e.statusCode == 400 && batch.isNotEmpty) {
            // A malformed batch would block the queue forever: drop it.
            debugPrint('[tracking] dropping a batch the server refused: ${e.message}');
            await repo.delete(batch.map((p) => p.seq));
            continue;
          }
          final msg = e.message.isEmpty ? e.code : e.message;
          await kv.set(KvKeys.trackingLastError, msg);
          return FlushResult(sent: sent, remaining: await repo.count(), error: msg, lastAnswer: last);
        }
      }
      return FlushResult(sent: sent, remaining: await repo.count(), lastAnswer: last);
    } finally {
      _flushing = false;
    }
  }
}
