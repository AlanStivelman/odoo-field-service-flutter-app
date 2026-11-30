import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/providers.dart';
import '../../../core/service_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/state_views.dart';
import '../models/outbox_op.dart';

/// Operations the server refused (rejected) or that clash with the server state (conflict): retry or discard.
class SyncIssuesScreen extends ConsumerWidget {
  const SyncIssuesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final issues = ref.watch(_issuesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncIssues, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: issues.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: '$e'),
        data: (list) => list.isEmpty
            ? EmptyState(icon: Icons.verified_outlined, title: l10n.noSyncIssues, message: l10n.noSyncIssuesMessage)
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: list.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Text(l10n.syncIssuesIntro, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant));
                  }
                  return _IssueCard(op: list[i - 1]);
                },
              ),
      ),
    );
  }
}

final _issuesProvider = StreamProvider<List<OutboxOp>>((ref) => ref.watch(outboxRepositoryProvider).watchIssues());

String opTypeLabel(AppLocalizations l10n, String type) => switch (type) {
      OpType.transition => l10n.opTransition,
      OpType.claim => l10n.opClaim,
      OpType.decline => l10n.opDecline,
      OpType.materialSet => l10n.opMaterial,
      OpType.photoAdd => l10n.opPhoto,
      OpType.signatureSet => l10n.opSignature,
      OpType.notesSet => l10n.opNotes,
      OpType.checklistSet => l10n.opChecklist,
      OpType.orderCreate => l10n.opOrderCreate,
      OpType.invoice => l10n.opInvoice,
      _ => type,
    };

String syncCodeLabel(AppLocalizations l10n, String? code) => switch (code) {
      'not_assigned' => l10n.codeNotAssigned,
      'order_closed' => l10n.codeOrderClosed,
      'invalid_transition' => l10n.codeInvalidTransition,
      'missing_requirement' => l10n.codeMissingRequirement,
      'already_taken' => l10n.codeAlreadyTaken,
      'not_allowed' => l10n.codeNotAllowed,
      'not_found' => l10n.codeNotFound,
      'insufficient_stock' => l10n.codeInsufficientStock,
      'invalid_payload' => l10n.codeInvalidPayload,
      'too_many_attempts' => l10n.codeTooManyAttempts,
      _ => code ?? '',
    };

class _IssueCard extends ConsumerWidget {
  const _IssueCard({required this.op});
  final OutboxOp op;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final order = op.orderId == null ? null : ref.watch(orderProvider(op.orderId!)).value;
    final engine = ref.read(syncEngineProvider);
    final conflict = op.status == OutboxStatus.conflict;
    final title = syncCodeLabel(l10n, op.lastCode);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(conflict ? Icons.compare_arrows : Icons.error_outline, color: theme.colorScheme.error),
            const SizedBox(width: 8),
            Expanded(child: Text(opTypeLabel(l10n, op.type), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800))),
            Chip(label: Text(conflict ? l10n.statusConflict : l10n.statusRejected), visualDensity: VisualDensity.compact),
          ]),
          if (order != null) Text('${order.name} · ${order.customer?.name ?? ''}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          if (title.isNotEmpty) Text(title, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error, fontWeight: FontWeight.w700)),
          if ((op.lastError ?? '').isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(op.lastError!, style: theme.textTheme.bodyMedium)),
          const SizedBox(height: 4),
          Text(l10n.issueRecorded(Fmt.dateTime(op.deviceTime, locale)), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  await engine.discard(op);
                },
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.discard),
                style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () async {
                  await engine.retry(op);
                  ref.read(syncControllerProvider).syncNow(force: true);
                },
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
