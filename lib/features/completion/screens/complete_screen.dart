import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/providers.dart';
import '../../../core/service_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/big_button.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/snack.dart';
import '../../../core/widgets/state_views.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/domain/state_machine.dart';
import '../../orders/domain/work_timer.dart';
import '../../orders/models/order.dart';
import '../../orders/models/order_state.dart';
import '../../session/providers/session_provider.dart';
import '../../sync/models/outbox_op.dart';

/// Before completion: a summary with what is still missing. After completion: invoice and service report.
class CompleteScreen extends ConsumerStatefulWidget {
  const CompleteScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<CompleteScreen> createState() => _CompleteScreenState();
}

class _CompleteScreenState extends ConsumerState<CompleteScreen> {
  bool _busy = false;
  final TextEditingController _email = TextEditingController();
  bool _emailInit = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _complete(Order order) async {
    setState(() => _busy = true);
    try {
      await ref.read(jobActionsProvider).complete(order);
    } on MissingRequirementsException {
      if (mounted) showSnack(context, context.l10n.completeBlocked, error: true);
    } catch (_) {
      if (mounted) showSnack(context, context.l10n.somethingWentWrong, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _invoice(String action) async {
    setState(() => _busy = true);
    try {
      await ref.read(jobActionsProvider).invoice(widget.orderId, action, email: action == 'send' ? _email.text.trim() : null);
      if (!mounted) return;
      final online = ref.read(connectivityServiceProvider).isOnline;
      showSnack(context, online ? context.l10n.invoiceQueued : context.l10n.invoiceQueuedOffline);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _document(Order order, {required bool report, bool share = false}) async {
    final l10n = context.l10n;
    if (!ref.read(connectivityServiceProvider).isOnline) {
      showSnack(context, l10n.pdfNeedsConnection, error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final docs = ref.read(documentServiceProvider);
      final path = report ? '/api/fsm/v1/orders/${order.id}/report.pdf' : (order.invoice?.pdfUrl.isNotEmpty == true ? order.invoice!.pdfUrl : '/api/fsm/v1/orders/${order.id}/invoice.pdf');
      final name = report ? 'service-report-${order.name.replaceAll('/', '-')}.pdf' : 'invoice-${(order.invoice?.name ?? order.name).replaceAll('/', '-')}.pdf';
      final File file = await docs.download(path, name);
      if (share) {
        await docs.share(file);
      } else {
        final ok = await docs.open(file);
        if (!ok && mounted) showSnack(context, l10n.cannotOpenPdf, error: true);
      }
    } catch (_) {
      if (mounted) showSnack(context, l10n.pdfDownloadFailed, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(orderProvider(widget.orderId));
    final ops = ref.watch(orderOpsProvider(widget.orderId)).value ?? const <OutboxOp>[];
    return async.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(message: '$e')),
      data: (order) {
        if (order == null) return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.search_off, title: l10n.jobNotFound));
        if (!_emailInit) {
          _emailInit = true;
          _email.text = order.customer?.email ?? '';
        }
        final completed = order.state == OrderState.completed;
        return Scaffold(
          appBar: AppBar(title: Text(completed ? l10n.invoiceAndReport : l10n.completeJob, style: const TextStyle(fontWeight: FontWeight.w800))),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              if (completed) _CompletedBanner(order: order, ops: ops),
              if (!completed) _Summary(order: order) else _SummaryCompact(order: order),
              if (completed) ...[const SizedBox(height: 12), _InvoiceSection(order: order, ops: ops, emailController: _email, busy: _busy, onInvoice: _invoice, onDocument: _document)],
            ],
          ),
          bottomNavigationBar: completed ? null : _CompleteBar(order: order, busy: _busy, onComplete: () => _complete(order)),
        );
      },
    );
  }
}

class _CompleteBar extends ConsumerWidget {
  const _CompleteBar({required this.order, required this.busy, required this.onComplete});
  final Order order;
  final bool busy;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final features = ref.watch(configProvider).features;
    final missing = OrderStateMachine.missingForCompletion(order, features: features);
    final canComplete = order.state == OrderState.inProgress && missing.isEmpty;
    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (order.state != OrderState.inProgress)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l10n.completeOnlyInProgress, style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w600))),
            BigButton(label: l10n.completeJob, icon: Icons.task_alt, color: const Color(0xFF0F766E), busy: busy, onPressed: canComplete ? onComplete : null),
          ]),
        ),
      ),
    );
  }
}

String requirementLabel(AppLocalizations l10n, Requirement r) => switch (r) {
      Requirement.signature => l10n.reqSignature,
      Requirement.photosBefore => l10n.reqPhotosBefore,
      Requirement.photosAfter => l10n.reqPhotosAfter,
      Requirement.checklist => l10n.reqChecklist,
    };

String _requirementRoute(int id, Requirement r) => switch (r) {
      Requirement.signature => '/job/$id/signature',
      Requirement.photosBefore || Requirement.photosAfter => '/job/$id/photos',
      Requirement.checklist => '/job/$id',
    };

class _Summary extends ConsumerWidget {
  const _Summary({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final config = ref.watch(configProvider);
    final locale = ref.watch(localeProvider).languageCode;
    final missing = OrderStateMachine.missingForCompletion(order, features: config.features);
    final t = WorkTimer.compute(events: order.events, timeLogs: order.timeLogs, serverTimer: order.timer, now: DateTime.now());
    final materialsTotal = order.materials.fold<double>(0, (s, m) => s + m.subtotal);
    final before = order.photos.where((p) => p.kind == 'before').length;
    final after = order.photos.where((p) => p.kind == 'after').length;
    final done = order.checklist.where((c) => c.done).length;
    final estimate = order.estimate;

    Widget row(IconData icon, String label, String value, {bool ok = true}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(children: [
            Icon(icon, size: 22, color: ok ? theme.colorScheme.primary : theme.colorScheme.error),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
            Text(value, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800, color: ok ? null : theme.colorScheme.error)),
          ]),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (missing.isNotEmpty)
        Card(
          color: theme.colorScheme.errorContainer.withValues(alpha: 0.6),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.block, color: theme.colorScheme.error),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.completeBlockedTitle, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.error))),
              ]),
              const SizedBox(height: 8),
              for (final r in missing)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.radio_button_unchecked, color: theme.colorScheme.error),
                  title: Text(requirementLabel(l10n, r), style: const TextStyle(fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(_requirementRoute(order.id, r)),
                ),
            ]),
          ),
        )
      else
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF16A34A).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            const Icon(Icons.verified_outlined, color: Color(0xFF16A34A)),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.readyToComplete, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF15803D)))),
          ]),
        ),
      const SizedBox(height: 12),
      SectionCard(
        title: l10n.summary,
        icon: Icons.fact_check_outlined,
        child: Column(children: [
          row(Icons.timer_outlined, l10n.timerWorked, Fmt.duration(t.worked, l10n)),
          if (order.plannedMinutes > 0) row(Icons.hourglass_bottom, l10n.timerPlanned, Fmt.minutes(order.plannedMinutes, l10n)),
          row(Icons.build_outlined, l10n.materials, '${order.materials.length}'),
          row(Icons.photo_camera_outlined, l10n.photos, l10n.photosBeforeAfter(before, after),
              ok: !(missing.contains(Requirement.photosBefore) || missing.contains(Requirement.photosAfter))),
          row(Icons.draw_outlined, l10n.signature, order.signature == null ? l10n.missing : l10n.collected, ok: !missing.contains(Requirement.signature)),
          if (order.checklist.isNotEmpty) row(Icons.checklist, l10n.checklist, '$done / ${order.checklist.length}', ok: !missing.contains(Requirement.checklist)),
        ]),
      ),
      if (estimate != null && config.features.showPrices) ...[
        const SizedBox(height: 12),
        SectionCard(
          title: l10n.estimate,
          icon: Icons.request_quote_outlined,
          child: Column(children: [
            _MoneyRow(l10n.estimateLabor, estimate.laborAmount, config.currency, locale),
            _MoneyRow(l10n.materials, materialsTotal, config.currency, locale),
            if (estimate.feesAmount > 0) _MoneyRow(l10n.estimateFees, estimate.feesAmount, config.currency, locale),
            const Divider(height: 20),
            _MoneyRow(l10n.estimateTotal, estimate.laborAmount + materialsTotal + estimate.feesAmount, config.currency, locale, bold: true),
          ]),
        ),
      ],
    ]);
  }
}

class _SummaryCompact extends ConsumerWidget {
  const _SummaryCompact({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final config = ref.watch(configProvider);
    final locale = ref.watch(localeProvider).languageCode;
    final t = WorkTimer.compute(events: order.events, timeLogs: order.timeLogs, serverTimer: order.timer, now: DateTime.now());
    final estimate = order.estimate;
    return SectionCard(
      title: l10n.summary,
      icon: Icons.fact_check_outlined,
      child: Column(children: [
        _TextRow(l10n.timerWorked, Fmt.duration(t.worked, l10n)),
        _TextRow(l10n.materials, '${order.materials.length}'),
        _TextRow(l10n.photos, '${order.photos.length}'),
        _TextRow(l10n.signature, order.signature?.signerName ?? l10n.missing),
        if (estimate != null && config.features.showPrices) ...[
          const Divider(height: 20),
          _MoneyRow(l10n.estimateTotal, estimate.total, config.currency, locale, bold: true),
        ],
      ]),
    );
  }
}

class _TextRow extends StatelessWidget {
  const _TextRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.w700))]),
      );
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow(this.label, this.amount, this.currency, this.locale, {this.bold = false});
  final String label;
  final double amount;
  final dynamic currency;
  final String locale;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800) : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: style), Text(Fmt.money(amount, currency, locale: locale), style: style)]),
    );
  }
}

class _CompletedBanner extends StatelessWidget {
  const _CompletedBanner({required this.order, required this.ops});
  final Order order;
  final List<OutboxOp> ops;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pendingTransition = ops.any((o) => o.type == OpType.transition && o.status.isInFlight);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF16A34A).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        const Icon(Icons.check_circle, size: 36, color: Color(0xFF16A34A)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.jobCompleted, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: const Color(0xFF15803D))),
            if (pendingTransition) Text(l10n.willBeSentWhenOnline, style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
      ]),
    );
  }
}

class _InvoiceSection extends ConsumerWidget {
  const _InvoiceSection({required this.order, required this.ops, required this.emailController, required this.busy, required this.onInvoice, required this.onDocument});

  final Order order;
  final List<OutboxOp> ops;
  final TextEditingController emailController;
  final bool busy;
  final Future<void> Function(String action) onInvoice;
  final Future<void> Function(Order order, {required bool report, bool share}) onDocument;

  bool _has(String action) => ops.any((o) => o.type == OpType.invoice && o.payload['action'] == action && o.status.isInFlight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final config = ref.watch(configProvider);
    final locale = ref.watch(localeProvider).languageCode;
    final features = config.features;
    final invoice = order.invoice;
    final creating = _has('create');
    final posting = _has('post');
    final sending = _has('send');
    final haveOrWillHave = invoice != null || creating;
    final isDraft = invoice == null || invoice.state == 'draft';

    final queued = <String>[
      if (creating) l10n.invoiceActionCreate,
      if (posting) l10n.invoiceActionPost,
      if (sending) l10n.invoiceActionSend,
    ];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (features.invoiceCreate || invoice != null)
        SectionCard(
          title: l10n.invoice,
          icon: Icons.receipt_long_outlined,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (invoice != null) ...[
              Row(children: [
                Expanded(child: Text(invoice.name.isEmpty ? l10n.invoiceDraftName : invoice.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                Chip(label: Text(_invoiceState(l10n, invoice.state))),
              ]),
              Text(Fmt.money(invoice.amountTotal, config.currency, locale: locale), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              if (invoice.sentAt != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l10n.invoiceSentAt(Fmt.dateTime(invoice.sentAt!, locale)), style: theme.textTheme.bodySmall)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: OutlinedButton.icon(onPressed: busy ? null : () => onDocument(order, report: false), icon: const Icon(Icons.picture_as_pdf_outlined), label: Text(l10n.viewPdf))),
                const SizedBox(width: 8),
                IconButton.outlined(onPressed: busy ? null : () => onDocument(order, report: false, share: true), icon: const Icon(Icons.ios_share), tooltip: l10n.share),
              ]),
            ] else
              Text(creating ? l10n.invoiceNotCreatedYet : l10n.noInvoiceYet, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            if (queued.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: theme.colorScheme.tertiary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Icon(Icons.schedule_send_outlined, color: theme.colorScheme.tertiary),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l10n.invoiceQueuedList(queued.join(', ')), style: TextStyle(color: theme.colorScheme.tertiary, fontWeight: FontWeight.w700))),
                ]),
              ),
            ],
            const SizedBox(height: 16),
            if (features.invoiceCreate && invoice == null && !creating) BigButton(label: l10n.createInvoice, icon: Icons.receipt_long, busy: busy, onPressed: () => onInvoice('create')),
            if (features.invoicePost && haveOrWillHave && isDraft && !posting && !sending) ...[
              const SizedBox(height: 10),
              BigButton(label: l10n.postInvoice, icon: Icons.verified_outlined, outlined: true, busy: busy, onPressed: () => onInvoice('post')),
            ],
            if (features.invoiceSend && haveOrWillHave && !sending) ...[
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: l10n.sendToEmail, prefixIcon: const Icon(Icons.mail_outline)),
              ),
              const SizedBox(height: 10),
              BigButton(label: l10n.sendToCustomer, icon: Icons.send, busy: busy, outlined: invoice == null && !creating, onPressed: () => onInvoice('send')),
            ],
          ]),
        ),
      const SizedBox(height: 12),
      SectionCard(
        title: l10n.serviceReport,
        icon: Icons.description_outlined,
        child: Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: busy ? null : () => onDocument(order, report: true), icon: const Icon(Icons.picture_as_pdf_outlined), label: Text(l10n.viewServiceReport))),
          const SizedBox(width: 8),
          IconButton.outlined(onPressed: busy ? null : () => onDocument(order, report: true, share: true), icon: const Icon(Icons.ios_share), tooltip: l10n.share),
        ]),
      ),
    ]);
  }

  String _invoiceState(AppLocalizations l10n, String state) => switch (state) {
        'draft' => l10n.invoiceDraft,
        'posted' => l10n.invoicePosted,
        'paid' => l10n.invoicePaid,
        'cancel' => l10n.invoiceCancelled,
        _ => state,
      };
}
