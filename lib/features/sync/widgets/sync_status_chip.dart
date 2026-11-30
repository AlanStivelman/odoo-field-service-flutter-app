import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/providers.dart';
import '../../../core/service_providers.dart';
import '../../../core/utils/formatters.dart';
import '../data/sync_engine.dart';

/// Online / offline, number of pending changes and last sync time. Tap for details and "Sync now".
class SyncStatusChip extends ConsumerWidget {
  const SyncStatusChip({super.key, this.compact = false});

  /// Short text (icon and count only) for crowded app bars.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final online = ref.watch(onlineProvider).value ?? true;
    final status = ref.watch(syncStatusProvider).value ?? const SyncStatus();
    final pending = ref.watch(outboxPendingCountProvider).value ?? 0;
    final issues = ref.watch(outboxIssueCountProvider).value ?? 0;
    final scheme = Theme.of(context).colorScheme;

    final bool offline = !online || status.phase == SyncPhase.offline;
    final bool syncing = status.phase == SyncPhase.syncing && !offline;
    final bool error = status.phase == SyncPhase.error || issues > 0;

    IconData icon;
    Color color;
    String text;
    if (offline) {
      icon = Icons.cloud_off_outlined;
      color = scheme.error;
      text = pending > 0 ? l10n.offlinePending(pending) : l10n.offline;
    } else if (syncing) {
      icon = Icons.sync;
      color = scheme.primary;
      text = l10n.syncing;
    } else if (error) {
      icon = Icons.error_outline;
      color = scheme.error;
      text = issues > 0 ? l10n.syncIssuesCount(issues) : l10n.syncFailed;
    } else if (pending > 0) {
      icon = Icons.cloud_upload_outlined;
      color = scheme.tertiary;
      text = l10n.pendingChanges(pending);
    } else {
      icon = Icons.cloud_done_outlined;
      color = scheme.primary;
      text = status.lastSyncAt == null ? l10n.online : Fmt.relative(status.lastSyncAt!, l10n);
    }

    final shown = compact ? (offline || error ? (pending > 0 ? '$pending' : l10n.offline) : (syncing ? '' : (pending > 0 ? '$pending' : ''))) : text;
    return Semantics(
      button: true,
      label: text,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _showDetails(context, ref),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            syncing
                ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: color))
                : Icon(icon, size: 18, color: color),
            if (shown.isNotEmpty) const SizedBox(width: 6),
            if (shown.isNotEmpty) Flexible(child: Text(shown, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12.5), overflow: TextOverflow.ellipsis)),
          ]),
        ),
      ),
    );
  }

  void _showDetails(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(context: context, builder: (_) => const _SyncDetailsSheet());
  }
}

class _SyncDetailsSheet extends ConsumerWidget {
  const _SyncDetailsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(localeProvider).languageCode;
    final online = ref.watch(onlineProvider).value ?? true;
    final status = ref.watch(syncStatusProvider).value ?? const SyncStatus();
    final pending = ref.watch(outboxPendingCountProvider).value ?? 0;
    final issues = ref.watch(outboxIssueCountProvider).value ?? 0;
    final syncing = status.phase == SyncPhase.syncing;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.syncStatusTitle, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          _Row(Icons.wifi, l10n.connection, online ? l10n.online : l10n.offline),
          _Row(Icons.cloud_upload_outlined, l10n.waitingToSend, '$pending'),
          _Row(Icons.history, l10n.lastSync, status.lastSyncAt == null ? l10n.never : Fmt.dateTime(status.lastSyncAt!, locale)),
          if (status.lastError != null) _Row(Icons.error_outline, l10n.lastError, status.lastError!),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: syncing
                ? null
                : () {
                    ref.read(syncControllerProvider).syncNow(force: true);
                    Navigator.of(context).pop();
                  },
            icon: const Icon(Icons.sync),
            label: Text(l10n.syncNow),
          ),
          if (issues > 0) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                context.push('/settings/sync-issues');
              },
              icon: const Icon(Icons.rule),
              label: Text(l10n.syncIssuesCount(issues)),
            ),
          ],
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
        const SizedBox(width: 12),
        Flexible(child: Text(value, textAlign: TextAlign.end, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700))),
      ]),
    );
  }
}
