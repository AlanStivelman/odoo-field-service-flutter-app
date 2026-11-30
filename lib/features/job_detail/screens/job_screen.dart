import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/service_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/launchers.dart';
import '../../../core/widgets/auth_image.dart';
import '../../../core/widgets/big_button.dart';
import '../../../core/widgets/order_widgets.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/snack.dart';
import '../../../core/widgets/state_views.dart';
import '../../jobs/providers/jobs_providers.dart';
import '../../orders/data/job_actions.dart';
import '../../orders/data/order_repository.dart';
import '../../orders/domain/state_machine.dart';
import '../../orders/models/order.dart';
import '../../orders/models/order_state.dart';
import '../../proof/widgets/photo_thumb.dart';
import '../../session/providers/session_provider.dart';
import '../../sync/widgets/sync_status_chip.dart';
import '../widgets/checklist_card.dart';
import '../widgets/customer_card.dart';
import '../widgets/job_map.dart';
import '../widgets/notes_card.dart';
import '../widgets/pause_sheet.dart';
import '../widgets/work_timer_card.dart';

/// Job detail and active job: everything about one order, with the big one-tap status button at the bottom.
class JobScreen extends ConsumerStatefulWidget {
  const JobScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<JobScreen> createState() => _JobScreenState();
}

class _JobScreenState extends ConsumerState<JobScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on InvalidTransitionException {
      if (mounted) showSnack(context, context.l10n.invalidTransition, error: true);
    } on MissingRequirementsException {
      if (mounted) showSnack(context, context.l10n.completeBlocked, error: true);
    } on PauseReasonException {
      if (mounted) showSnack(context, context.l10n.pauseReasonMissing, error: true);
    } catch (e) {
      if (mounted) showSnack(context, context.l10n.somethingWentWrong, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _perform(Order order, JobAction action) async {
    final l10n = context.l10n;
    final config = ref.read(configProvider);
    switch (action) {
      case JobAction.complete:
        context.push('/job/${order.id}/complete');
      case JobAction.pause:
        final result = await showPauseSheet(context, config.holdReasons);
        if (result == null || !mounted) return;
        await _run(() => ref.read(jobActionsProvider).pause(order.id, reason: result.reason, note: result.note));
      case JobAction.release:
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.releaseTitle),
            content: Text(l10n.releaseMessage),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.releaseConfirm)),
            ],
          ),
        );
        if (ok != true || !mounted) return;
        await _run(() => ref.read(jobActionsProvider).release(order));
        if (mounted) context.go('/');
      default:
        await _run(() => ref.read(jobActionsProvider).perform(order, action));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(orderProvider(widget.orderId));
    return async.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(message: '$e')),
      data: (order) {
        if (order == null) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(icon: Icons.search_off, title: l10n.jobNotFound, message: l10n.jobNotFoundMessage, action: FilledButton(onPressed: () => context.go('/'), child: Text(l10n.backToJobs))),
          );
        }
        return _JobView(order: order, busy: _busy, onAction: (a) => _perform(order, a));
      },
    );
  }
}

class _JobView extends ConsumerWidget {
  const _JobView({required this.order, required this.busy, required this.onAction});

  final Order order;
  final bool busy;
  final void Function(JobAction) onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final config = ref.watch(configProvider);
    final me = ref.watch(myPositionProvider);
    final isOffer = order.isOffer;
    final state = order.state;
    final showTimer = !isOffer && (state == OrderState.inProgress || state == OrderState.onHold || state == OrderState.completed || order.events.any((e) => e.to == 'in_progress'));
    final editable = !isOffer && !state.isTerminalLocked;

    return Scaffold(
      appBar: AppBar(
        title: Text(order.name.isEmpty ? l10n.newJobPlaceholder : order.name, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [const Padding(padding: EdgeInsetsDirectional.only(end: 8), child: SyncStatusChip(compact: true))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _HeaderCard(order: order),
          if (order.removed) ...[
            const SizedBox(height: 12),
            _Banner(icon: Icons.warning_amber_rounded, text: l10n.noLongerAssignedMessage, color: theme.colorScheme.error),
          ],
          if (order.pendingStateChange) ...[
            const SizedBox(height: 12),
            _Banner(icon: Icons.cloud_upload_outlined, text: l10n.statusWillSync, color: theme.colorScheme.tertiary),
          ],
          if (showTimer) ...[const SizedBox(height: 12), WorkTimerCard(order: order)],
          const SizedBox(height: 12),
          CustomerCard(order: order),
          const SizedBox(height: 12),
          _LocationCard(order: order, me: me),
          if (order.description.isNotEmpty || order.instructions.isNotEmpty) ...[
            const SizedBox(height: 12),
            SectionCard(
              title: l10n.instructions,
              icon: Icons.info_outline,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (order.description.isNotEmpty) Text(order.description, style: theme.textTheme.bodyLarge),
                if (order.instructions.isNotEmpty) ...[
                  if (order.description.isNotEmpty) const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(12)),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.warning_amber_rounded, size: 20, color: theme.colorScheme.tertiary),
                      const SizedBox(width: 8),
                      Expanded(child: Text(order.instructions, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
                    ]),
                  ),
                ],
              ]),
            ),
          ],
          if (order.checklist.isNotEmpty && !isOffer) ...[const SizedBox(height: 12), ChecklistCard(order: order, editable: editable)],
          if (!isOffer) ...[
            const SizedBox(height: 12),
            _MaterialsCard(order: order, locale: locale),
            const SizedBox(height: 12),
            _PhotosCard(order: order),
            const SizedBox(height: 12),
            _SignatureCard(order: order),
            const SizedBox(height: 12),
            NotesCard(order: order, editable: editable || state == OrderState.completed),
            if (order.events.isNotEmpty) ...[const SizedBox(height: 12), _HistoryCard(order: order, locale: locale)],
          ],
          if (state == OrderState.completed && config.features.invoiceCreate) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push('/job/${order.id}/complete'),
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(l10n.invoiceAndReport),
            ),
          ],
        ],
      ),
      bottomNavigationBar: _ActionBar(order: order, busy: busy, onAction: onAction),
    );
  }
}

extension on OrderState {
  /// Completed and cancelled orders are read-only for most things.
  bool get isTerminalLocked => this == OrderState.completed || this == OrderState.cancelled;
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700))),
        ]),
      );
}

class _HeaderCard extends ConsumerWidget {
  const _HeaderCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final start = order.scheduledStart;
    final color = StateColors.parse(order.serviceType?.colorHex ?? '', fallback: theme.colorScheme.primary);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(width: 6, color: color),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  PriorityBadge(order.priority),
                  if (!order.isOffer) StateChip(order.state),
                  ServiceTypeTag(order.serviceType),
                ]),
                const SizedBox(height: 12),
                if (start != null)
                  Row(children: [
                    Icon(Icons.schedule, size: 20, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('${Fmt.dayLabel(start, l10n, locale)}, ${Fmt.timeRange(start, order.scheduledEnd, locale)}',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                  ]),
                if (order.plannedMinutes > 0) ...[
                  const SizedBox(height: 6),
                  Row(children: [
                    Icon(Icons.hourglass_bottom, size: 20, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Text(l10n.plannedTime(Fmt.minutes(order.plannedMinutes, l10n)), style: theme.textTheme.bodyMedium),
                  ]),
                ],
                if (order.team.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(children: [
                    Icon(Icons.groups_outlined, size: 20, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Text(order.team, style: theme.textTheme.bodyMedium),
                  ]),
                ],
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _LocationCard extends ConsumerWidget {
  const _LocationCard({required this.order, required this.me});
  final Order order;
  final dynamic me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final address = order.address.display;
    return SectionCard(
      title: l10n.location,
      icon: Icons.place_outlined,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (address.isNotEmpty) Text(address, style: theme.textTheme.bodyLarge),
        if (order.hasLocation) ...[
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => context.push('/job/${order.id}/map'),
            child: AbsorbPointer(child: JobMap(jobLat: order.latitude!, jobLng: order.longitude!, me: me)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.tonalIcon(
              onPressed: () => showNavigateSheet(context, order.latitude!, order.longitude!),
              icon: const Icon(Icons.navigation_outlined),
              label: Text(l10n.navigate),
            ),
          ),
        ] else
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(l10n.noCoordinates, style: theme.textTheme.bodySmall)),
      ]),
    );
  }
}

/// Choose Google Maps / Apple Maps / Waze.
Future<void> showNavigateSheet(BuildContext context, double lat, double lng) {
  final l10n = context.l10n;
  final isIos = Theme.of(context).platform == TargetPlatform.iOS;
  return showModalBottomSheet<void>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(title: Text(l10n.navigateWith, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
        ListTile(leading: const Icon(Icons.map_outlined), title: const Text('Google Maps'), onTap: () { Navigator.pop(ctx); Launchers.googleMaps(lat, lng); }),
        if (isIos) ListTile(leading: const Icon(Icons.map), title: const Text('Apple Maps'), onTap: () { Navigator.pop(ctx); Launchers.appleMaps(lat, lng); }),
        ListTile(leading: const Icon(Icons.directions_car_outlined), title: const Text('Waze'), onTap: () { Navigator.pop(ctx); Launchers.waze(lat, lng); }),
        const SizedBox(height: 8),
      ]),
    ),
  );
}

class _MaterialsCard extends ConsumerWidget {
  const _MaterialsCard({required this.order, required this.locale});
  final Order order;
  final String locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final config = ref.watch(configProvider);
    final lines = order.materials;
    final total = lines.fold<double>(0, (s, m) => s + m.subtotal);
    return SectionCard(
      title: '${l10n.materials}${lines.isEmpty ? '' : ' (${lines.length})'}',
      icon: Icons.build_outlined,
      action: TextButton(onPressed: () => context.push('/job/${order.id}/materials'), child: Text(config.features.allowAddProducts ? l10n.manage : l10n.view)),
      child: lines.isEmpty
          ? Text(l10n.noMaterials, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))
          : Column(children: [
              for (final m in lines.take(4))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Expanded(child: Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
                    const SizedBox(width: 8),
                    Text('× ${Fmt.qty(m.qty, locale: locale)}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                    if (config.features.showPrices) ...[
                      const SizedBox(width: 12),
                      Text(Fmt.money(m.subtotal, config.currency, locale: locale), style: theme.textTheme.bodyMedium),
                    ],
                  ]),
                ),
              if (lines.length > 4) Align(alignment: AlignmentDirectional.centerStart, child: Text(l10n.andMore(lines.length - 4), style: theme.textTheme.bodySmall)),
              if (config.features.showPrices) ...[
                const Divider(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(l10n.materialsTotal, style: theme.textTheme.bodyMedium),
                  Text(Fmt.money(total, config.currency, locale: locale), style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                ]),
              ],
            ]),
    );
  }
}

class _PhotosCard extends StatelessWidget {
  const _PhotosCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final photos = order.photos;
    return SectionCard(
      title: '${l10n.photos}${photos.isEmpty ? '' : ' (${photos.length})'}',
      icon: Icons.photo_camera_outlined,
      action: TextButton(onPressed: () => context.push('/job/${order.id}/photos'), child: Text(l10n.manage)),
      child: photos.isEmpty
          ? Text(l10n.noPhotos, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))
          : SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => PhotoThumb(photo: photos[i], onTap: () => context.push('/job/${order.id}/photos')),
              ),
            ),
    );
  }
}

class _SignatureCard extends ConsumerWidget {
  const _SignatureCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final sig = order.signature;
    return SectionCard(
      title: l10n.signature,
      icon: Icons.draw_outlined,
      action: TextButton(onPressed: () => context.push('/job/${order.id}/signature'), child: Text(sig == null ? l10n.collect : l10n.redo)),
      child: sig == null
          ? Text(order.required.signature ? l10n.signatureRequiredHint : l10n.noSignature, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))
          : Row(children: [
              Container(
                width: 120,
                height: 64,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: theme.colorScheme.outlineVariant)),
                child: AuthImage(filePath: sig.filePath, serverPath: sig.url, fit: BoxFit.contain),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(sig.signerName, style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (sig.signedAt != null) Text(Fmt.dateTime(sig.signedAt!, locale), style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  UploadBadge(sig.uploadState, compact: false),
                ]),
              ),
            ]),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.order, required this.locale});
  final Order order;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final events = [...order.events]..sort((a, b) => a.at.compareTo(b.at));
    return SectionCard(
      title: l10n.history,
      icon: Icons.timeline,
      child: Column(children: [
        for (final e in events.reversed.take(8))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: StateColors.of(OrderState.parse(e.to)), shape: BoxShape.circle)),
              const SizedBox(width: 10),
              Expanded(child: Text(stateLabel(l10n, OrderState.parse(e.to)), style: const TextStyle(fontWeight: FontWeight.w600))),
              if (e.local) Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: Icon(Icons.cloud_upload_outlined, size: 16, color: theme.colorScheme.tertiary)),
              Text(Fmt.dateTime(e.at, locale), style: theme.textTheme.bodySmall),
            ]),
          ),
      ]),
    );
  }
}

/// Bottom bar: the big one-tap button plus pause / release.
class _ActionBar extends ConsumerWidget {
  const _ActionBar({required this.order, required this.busy, required this.onAction});

  final Order order;
  final bool busy;
  final void Function(JobAction) onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final config = ref.watch(configProvider);
    final theme = Theme.of(context);

    Widget content;
    if (order.isOffer) {
      content = order.claimPending
          ? BigButton(label: l10n.waitingForServer, onPressed: null, busy: true)
          : BigButton(label: l10n.acceptJob, icon: Icons.check_circle_outline, onPressed: () => ref.read(jobActionsProvider).claim(order));
    } else if (order.removed) {
      return const SizedBox.shrink();
    } else {
      final actions = OrderStateMachine.actions(order.state, allowRelease: config.features.allowRelease, allowDecline: config.features.allowDecline);
      if (actions.isEmpty) return const SizedBox.shrink();
      final primary = actions.first;
      final secondary = actions.skip(1).toList();
      content = Column(mainAxisSize: MainAxisSize.min, children: [
        BigButton(
          label: _label(l10n, primary),
          icon: _icon(primary),
          busy: busy,
          color: primary == JobAction.complete ? const Color(0xFF0F766E) : StateColors.of(OrderStateMachine.targetOf(primary)),
          onPressed: () => onAction(primary),
        ),
        if (secondary.isNotEmpty) ...[
          const SizedBox(height: 10),
          Row(children: [
            for (var i = 0; i < secondary.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : () => onAction(secondary[i]),
                    icon: Icon(_icon(secondary[i])),
                    label: Text(_label(l10n, secondary[i]), maxLines: 1, overflow: TextOverflow.ellipsis),
                    style: secondary[i] == JobAction.release ? OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error) : null,
                  ),
                ),
              ),
            ],
          ]),
        ],
      ]);
    }

    return Material(
      elevation: 8,
      color: theme.colorScheme.surface,
      child: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: content)),
    );
  }

  static String _label(AppLocalizations l10n, JobAction a) => switch (a) {
        JobAction.startTravel => l10n.actionStartTravel,
        JobAction.arrive => l10n.actionArrived,
        JobAction.startWork => l10n.actionStartWork,
        JobAction.pause => l10n.actionPause,
        JobAction.resume => l10n.actionResume,
        JobAction.complete => l10n.actionComplete,
        JobAction.release => l10n.actionRelease,
      };

  static IconData _icon(JobAction a) => switch (a) {
        JobAction.startTravel => Icons.directions_car,
        JobAction.arrive => Icons.flag_circle_outlined,
        JobAction.startWork => Icons.play_circle_outline,
        JobAction.pause => Icons.pause_circle_outline,
        JobAction.resume => Icons.play_circle_outline,
        JobAction.complete => Icons.task_alt,
        JobAction.release => Icons.undo,
      };
}
