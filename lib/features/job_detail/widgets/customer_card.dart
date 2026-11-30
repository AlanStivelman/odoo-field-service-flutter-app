import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/launchers.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/snack.dart';
import '../../orders/models/order.dart';

/// Customer name, contact person and one-tap call / WhatsApp / SMS / e-mail.
class CustomerCard extends StatelessWidget {
  const CustomerCard({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final customer = order.customer;
    final number = order.contactPhone.isNotEmpty ? order.contactPhone : (customer?.dialNumber ?? '');
    final email = customer?.email ?? '';

    Future<void> run(Future<bool> Function() action) async {
      final ok = await action();
      if (!ok && context.mounted) showSnack(context, l10n.cannotOpenLink, error: true);
    }

    return SectionCard(
      title: l10n.customer,
      icon: Icons.person_outline,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(customer?.name ?? '', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        if (order.contactName.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(l10n.contactPerson(order.contactName), style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
        if (number.isNotEmpty) ...[
          const SizedBox(height: 4),
          Directionality(textDirection: TextDirection.ltr, child: Text(number, style: theme.textTheme.bodyLarge)),
        ],
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 10, children: [
          if (number.isNotEmpty) _Action(Icons.call, l10n.call, () => run(() => Launchers.call(number)), primary: true),
          if (number.isNotEmpty) _Action(Icons.chat_outlined, l10n.whatsapp, () => run(() => Launchers.whatsapp(number))),
          if (number.isNotEmpty) _Action(Icons.sms_outlined, l10n.sms, () => run(() => Launchers.sms(number))),
          if (email.isNotEmpty) _Action(Icons.mail_outline, l10n.email, () => run(() => Launchers.email(email))),
        ]),
      ]),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.icon, this.label, this.onTap, {this.primary = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return primary
        ? FilledButton.tonalIcon(onPressed: onTap, icon: Icon(icon), label: Text(label), style: FilledButton.styleFrom(minimumSize: const Size(48, 48)))
        : OutlinedButton.icon(onPressed: onTap, icon: Icon(icon), label: Text(label), style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)));
  }
}
