import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/geo.dart';
import '../../../core/widgets/order_widgets.dart';
import '../../orders/models/order.dart';
import '../providers/jobs_providers.dart';

/// One job in a list: priority, number, state, customer, address, time, distance and service type.
class JobCard extends ConsumerWidget {
  const JobCard({super.key, required this.order, this.onTap, this.trailing, this.showState = true});

  final Order order;
  final VoidCallback? onTap;

  /// Extra content below the details (the "Accept" button of offers).
  final Widget? trailing;
  final bool showState;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final position = ref.watch(myPositionProvider);
    final pendingIds = ref.watch(pendingOrderIdsProvider).value ?? const <int>{};
    final unsynced = pendingIds.contains(order.id) || order.isLocalDraft;

    double? distanceKm = order.distanceKm;
    if (distanceKm == null && position != null && order.hasLocation) {
      distanceKm = distanceMeters(position.lat, position.lng, order.latitude!, order.longitude!) / 1000;
    }
    final serviceColor = StateColors.parse(order.serviceType?.colorHex ?? '', fallback: theme.colorScheme.primary);
    final start = order.scheduledStart;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(width: 6, color: serviceColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    PriorityBadge(order.priority),
                    if (order.priority > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        order.name.isEmpty ? l10n.newJobPlaceholder : order.name,
                        style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (unsynced)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: Tooltip(message: l10n.notSyncedYet, child: Icon(Icons.cloud_upload_outlined, size: 18, color: theme.colorScheme.tertiary)),
                      ),
                    if (showState && !order.isOffer) StateChip(order.state),
                  ]),
                  const SizedBox(height: 8),
                  Text(order.customer?.name ?? '', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (order.address.display.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.place_outlined, size: 18, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Expanded(child: Text(order.address.display, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium)),
                    ]),
                  ],
                  const SizedBox(height: 8),
                  Wrap(spacing: 14, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    if (start != null)
                      _Meta(Icons.schedule, '${Fmt.dayLabel(start, l10n, locale)}, ${Fmt.timeRange(start, order.scheduledEnd, locale)}'),
                    if (distanceKm != null) _Meta(Icons.near_me_outlined, Fmt.distanceKm(distanceKm, l10n, locale)),
                    ServiceTypeTag(order.serviceType),
                  ]),
                  if (order.removed)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(l10n.noLongerAssigned, style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.w700)),
                    ),
                  if (trailing != null) ...[const SizedBox(height: 12), trailing!],
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 4),
      Flexible(child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w600))),
    ]);
  }
}
