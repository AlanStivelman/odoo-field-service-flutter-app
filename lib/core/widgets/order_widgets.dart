import 'package:flutter/material.dart';

import '../../features/orders/models/order.dart';
import '../../features/orders/models/order_state.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// Localised name of an order state.
String stateLabel(AppLocalizations l10n, OrderState state) => switch (state) {
      OrderState.draft => l10n.stateDraft,
      OrderState.assigned => l10n.stateAssigned,
      OrderState.enRoute => l10n.stateEnRoute,
      OrderState.arrived => l10n.stateArrived,
      OrderState.inProgress => l10n.stateInProgress,
      OrderState.onHold => l10n.stateOnHold,
      OrderState.completed => l10n.stateCompleted,
      OrderState.cancelled => l10n.stateCancelled,
    };

class StateChip extends StatelessWidget {
  const StateChip(this.state, {super.key});
  final OrderState state;

  @override
  Widget build(BuildContext context) {
    final color = StateColors.of(state);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: dark ? 0.28 : 0.14), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(stateLabel(context.l10n, state),
            style: TextStyle(color: dark ? Color.lerp(color, Colors.white, 0.45) : color, fontWeight: FontWeight.w700, fontSize: 12.5)),
      ]),
    );
  }
}

/// Priority: 0 normal (hidden), 1 high, 2 urgent.
class PriorityBadge extends StatelessWidget {
  const PriorityBadge(this.priority, {super.key});
  final int priority;

  @override
  Widget build(BuildContext context) {
    if (priority <= 0) return const SizedBox.shrink();
    final urgent = priority >= 2;
    final color = urgent ? const Color(0xFFDC2626) : const Color(0xFFEA580C);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(urgent ? Icons.priority_high : Icons.arrow_upward, size: 14, color: Colors.white),
        const SizedBox(width: 3),
        Text(urgent ? context.l10n.priorityUrgent : context.l10n.priorityHigh,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11.5)),
      ]),
    );
  }
}

/// Coloured dot + name of the service type.
class ServiceTypeTag extends StatelessWidget {
  const ServiceTypeTag(this.type, {super.key});
  final ServiceTypeRef? type;

  @override
  Widget build(BuildContext context) {
    final t = type;
    if (t == null || t.name.isEmpty) return const SizedBox.shrink();
    final color = StateColors.parse(t.colorHex, fallback: Theme.of(context).colorScheme.primary);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
      const SizedBox(width: 6),
      Flexible(child: Text(t.name, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
    ]);
  }
}
