import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../orders/domain/work_timer.dart';
import '../../orders/models/order.dart';
import '../../orders/models/order_state.dart';
import '../../session/providers/session_provider.dart';

/// The real-time work timer. It is computed from the order events (and time logs) on every tick, never from a
/// counter, so it is right offline, after a restart and after the server catches up.
class WorkTimerCard extends ConsumerStatefulWidget {
  const WorkTimerCard({super.key, required this.order, this.now});

  final Order order;

  /// Fixed clock for tests.
  final DateTime Function()? now;

  @override
  ConsumerState<WorkTimerCard> createState() => _WorkTimerCardState();
}

class _WorkTimerCardState extends ConsumerState<WorkTimerCard> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.order.state == OrderState.inProgress) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  WorkTime _time() => WorkTimer.compute(
        events: widget.order.events,
        timeLogs: widget.order.timeLogs,
        serverTimer: widget.order.timer,
        now: (widget.now ?? DateTime.now)(),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final config = ref.watch(configProvider);
    final order = widget.order;
    final t = _time();
    final running = order.state == OrderState.inProgress;
    final paused = order.state == OrderState.onHold;
    final color = running ? const Color(0xFF16A34A) : paused ? const Color(0xFFEA580C) : theme.colorScheme.onSurfaceVariant;
    final estimate = order.estimate;

    return Card(
      color: Color.alphaBlend(color.withValues(alpha: 0.08), theme.colorScheme.surfaceContainerLow),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(running ? Icons.timer_outlined : paused ? Icons.pause_circle_outline : Icons.timer_off_outlined, color: color, size: 20),
            const SizedBox(width: 8),
            Text(running ? l10n.timerRunning : paused ? l10n.timerPaused : l10n.timerWorked, style: theme.textTheme.labelLarge?.copyWith(color: color, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 4),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              Fmt.clock(t.worked),
              key: const ValueKey('work-timer'),
              style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w800, color: color, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(alignment: WrapAlignment.center, spacing: 18, runSpacing: 4, children: [
            if (order.plannedMinutes > 0) _Fact(l10n.timerPlanned, Fmt.minutes(order.plannedMinutes, l10n)),
            _Fact(l10n.timerWorked, Fmt.duration(t.worked, l10n)),
            if (t.pausedSeconds > 0) _Fact(l10n.timerPausedFor, Fmt.duration(Duration(seconds: t.pausedSeconds), l10n)),
          ]),
          if (estimate != null && estimate.total > 0 && config.features.showPrices) ...[
            const Divider(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(l10n.runningEstimate, style: theme.textTheme.bodyMedium),
              Text(Fmt.money(estimate.total, config.currency, locale: locale), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            ]),
          ],
        ]),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(children: [
      Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
    ]);
  }
}
