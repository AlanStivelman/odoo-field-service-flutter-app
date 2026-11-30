import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/db/key_value_store.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/providers.dart';
import '../../../core/service_providers.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/json_utils.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/snack.dart';
import '../../session/models/remote_config.dart';
import '../../session/providers/session_provider.dart';
import '../data/tracking_service.dart';

String accessLabel(AppLocalizations l10n, LocationAccess a) => switch (a) {
      LocationAccess.always => l10n.accessAlways,
      LocationAccess.whileInUse => l10n.accessWhileInUse,
      LocationAccess.denied => l10n.accessDenied,
      LocationAccess.deniedForever => l10n.accessDeniedForever,
      LocationAccess.serviceDisabled => l10n.accessServiceDisabled,
      LocationAccess.notDetermined => l10n.accessNotDetermined,
    };

String idleReasonLabel(AppLocalizations l10n, TrackingIdleReason r) => switch (r) {
      TrackingIdleReason.none => l10n.trackingRunning,
      TrackingIdleReason.off => l10n.trackingIdleOff,
      TrackingIdleReason.outsideHours => l10n.trackingIdleOutsideHours,
      TrackingIdleReason.noJob => l10n.trackingIdleNoJob,
      TrackingIdleReason.noPermission => l10n.trackingIdleNoPermission,
      TrackingIdleReason.serviceDisabled => l10n.trackingIdleServiceOff,
      TrackingIdleReason.signedOut => l10n.trackingIdleSignedOut,
    };

/// Tracking state for support: permission, last fix, queue, battery and a manual "send now".
class TrackingDiagnosticsScreen extends ConsumerStatefulWidget {
  const TrackingDiagnosticsScreen({super.key});

  @override
  ConsumerState<TrackingDiagnosticsScreen> createState() => _TrackingDiagnosticsScreenState();
}

class _TrackingDiagnosticsScreenState extends ConsumerState<TrackingDiagnosticsScreen> {
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(trackingServiceProvider).refreshAccess());
  }

  Future<void> _sendNow() async {
    final l10n = context.l10n;
    setState(() => _sending = true);
    final result = await ref.read(trackingServiceProvider).sendNow();
    if (!mounted) return;
    setState(() => _sending = false);
    if (result.offline) {
      showSnack(context, l10n.offlineRefreshHint);
    } else if (result.error != null) {
      showSnack(context, result.error!, error: true);
    } else {
      showSnack(context, l10n.trackingSent(result.sent));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final config = ref.watch(configProvider);
    final state = ref.watch(trackingStateProvider).value ?? const TrackingState();
    final queue = ref.watch(trackingQueueSizeProvider).value ?? 0;
    final lastSendRaw = ref.watch(_lastSendProvider).value;
    final lastSend = parseDate(lastSendRaw);
    final fix = state.lastFix;
    final t = config.tracking;
    final needsPermission = state.access != LocationAccess.always;

    Widget row(String label, String value, {Color? color}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 4, child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
            Expanded(flex: 5, child: Text(value, textAlign: TextAlign.end, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: color))),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.trackingDiagnostics, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (state.running ? const Color(0xFF16A34A) : theme.colorScheme.outline).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Icon(state.running ? Icons.my_location : Icons.location_disabled, size: 32, color: state.running ? const Color(0xFF16A34A) : theme.colorScheme.outline),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(state.running ? l10n.trackingRunning : l10n.trackingStopped, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  Text(state.running ? (state.recording ? l10n.trackingRecording : l10n.trackingGeofenceOnly) : idleReasonLabel(l10n, state.idleReason), style: theme.textTheme.bodyMedium),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: l10n.trackingStatus,
            icon: Icons.tune,
            child: Column(children: [
              row(l10n.trackingMode, switch (t.mode) { TrackingMode.off => l10n.trackingModeOff, TrackingMode.onJob => l10n.trackingModeOnJob, TrackingMode.onShift => l10n.trackingModeOnShift }),
              if (t.mode == TrackingMode.onShift) row(l10n.workHours, '${_hours(t.workStart)} - ${_hours(t.workEnd)}'),
              row(l10n.trackingIntervals, l10n.trackingIntervalsValue(t.intervalMovingSeconds, t.intervalIdleSeconds)),
              row(l10n.locationPermission, accessLabel(l10n, state.access), color: needsPermission ? theme.colorScheme.error : null),
              row(l10n.battery, state.battery == null ? '-' : '${state.battery}%${state.charging ? ' ⚡' : ''}${state.lowBattery ? ' · ${l10n.lowBatteryMode}' : ''}'),
              row(l10n.lastFix, fix == null ? '-' : '${fix.lat.toStringAsFixed(5)}, ${fix.lng.toStringAsFixed(5)}\n±${(fix.accuracy ?? 0).round()} m · ${Fmt.time(fix.time, locale)}'),
              row(l10n.lastPointStored, state.lastRecordedAt == null ? '-' : Fmt.dateTime(state.lastRecordedAt!, locale)),
              row(l10n.pointsQueued, '$queue'),
              row(l10n.lastSend, lastSend == null ? l10n.never : Fmt.dateTime(lastSend, locale)),
              if (state.lastError != null) row(l10n.lastError, state.lastError!, color: theme.colorScheme.error),
            ]),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _sending ? null : _sendNow,
            icon: _sending ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5)) : const Icon(Icons.cloud_upload_outlined),
            label: Text(l10n.sendNow),
          ),
          if (needsPermission) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(onPressed: () => context.push('/location-permission'), icon: const Icon(Icons.location_on_outlined), label: Text(l10n.enableLocation)),
          ],
          if (t.privacyText.isNotEmpty) ...[
            const SizedBox(height: 12),
            SectionCard(title: l10n.privacy, icon: Icons.privacy_tip_outlined, child: Text(t.privacyText)),
          ],
        ],
      ),
    );
  }

  static String _hours(double h) {
    final hh = h.floor();
    final mm = ((h - hh) * 60).round();
    return '${hh.toString().padLeft(2, '0')}:${mm.toString().padLeft(2, '0')}';
  }
}

final _lastSendProvider = StreamProvider<String?>((ref) => ref.watch(keyValueStoreProvider).watch(KvKeys.trackingLastSend));
