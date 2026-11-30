import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/service_providers.dart';
import '../../../core/widgets/section_card.dart';
import '../../orders/models/order.dart';

/// Tick-off list. Items marked required (`*`) block completion when the server says so.
class ChecklistCard extends ConsumerWidget {
  const ChecklistCard({super.key, required this.order, this.editable = true});

  final Order order;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final done = order.checklist.where((c) => c.done).length;
    return SectionCard(
      title: l10n.checklist,
      icon: Icons.checklist,
      action: Text('$done / ${order.checklist.length}', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary)),
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 8),
      child: Column(children: [
        for (final item in order.checklist)
          CheckboxListTile(
            value: item.done,
            onChanged: editable ? (v) => ref.read(jobActionsProvider).toggleChecklist(order.id, item, v ?? false) : null,
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8),
            title: Text.rich(TextSpan(children: [
              TextSpan(
                text: item.name,
                style: TextStyle(fontWeight: FontWeight.w600, decoration: item.done ? TextDecoration.lineThrough : null, color: item.done ? theme.colorScheme.onSurfaceVariant : null),
              ),
              if (item.required) TextSpan(text: '  *', style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.w800)),
            ])),
            subtitle: item.required && !item.done ? Text(l10n.requiredItem, style: TextStyle(color: theme.colorScheme.error, fontSize: 12)) : null,
          ),
      ]),
    );
  }
}
