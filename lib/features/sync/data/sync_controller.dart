import 'dart:async';

import '../../../core/constants/app_config.dart';
import 'outbox_repository.dart';
import 'sync_engine.dart';

/// Decides *when* the [SyncEngine] runs: after local actions (debounced), on a timer, on resume, when the
/// connection comes back, on a push, on pull-to-refresh, and with exponential backoff after a failure.
class SyncController {
  SyncController({
    required this.engine,
    this.debounce = const Duration(seconds: 2),
    this.afterSync,
  });

  final SyncEngine engine;
  final Duration debounce;

  /// Called after every finished run (e.g. refresh the config every 6 hours).
  final Future<void> Function(SyncReport report)? afterSync;

  Timer? _debounceTimer;
  Timer? _pollTimer;
  Timer? _retryTimer;
  int _failures = 0;
  bool _enabled = false;
  bool _disposed = false;

  bool get isEnabled => _enabled;

  /// Starts automatic syncing (sign-in). [pollInterval] comes from `sync.poll_interval_s`.
  void start({Duration? pollInterval}) {
    _enabled = true;
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(pollInterval ?? const Duration(seconds: AppConfig.defaultPollIntervalSeconds), (_) => requestSoon(delay: Duration.zero));
  }

  void stop() {
    _enabled = false;
    _debounceTimer?.cancel();
    _pollTimer?.cancel();
    _retryTimer?.cancel();
    _failures = 0;
  }

  /// A local action happened (or the app resumed): sync shortly, merging bursts of actions into one run.
  void requestSoon({Duration? delay}) {
    if (!_enabled || _disposed) return;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(delay ?? debounce, () => unawaited(syncNow()));
  }

  /// Syncs immediately (pull-to-refresh, "Sync now", connectivity regained). [force] ignores the retry backoff.
  Future<SyncReport> syncNow({bool includeCatalog = false, bool force = false}) async {
    if (_disposed) return const SyncReport(skipped: true);
    _debounceTimer?.cancel();
    final report = await engine.run(includeCatalog: includeCatalog, ignoreBackoff: force);
    _retryTimer?.cancel();
    if (report.ok) {
      _failures = 0;
    } else if (_enabled && !_disposed) {
      _failures++;
      final delay = report.offline ? const Duration(seconds: 45) : OutboxRepository.backoff(_failures);
      _retryTimer = Timer(delay, () => unawaited(syncNow()));
    }
    await afterSync?.call(report);
    return report;
  }

  /// The connection came back.
  void onOnline() {
    if (!_enabled) return;
    _failures = 0;
    unawaited(syncNow(force: true));
  }

  void dispose() {
    _disposed = true;
    stop();
  }
}
