import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/providers.dart';
import '../../../core/service_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/snack.dart';
import '../../../core/widgets/state_views.dart';
import '../../orders/models/order.dart';
import '../../orders/models/order_state.dart';
import '../../session/providers/session_provider.dart';
import '../data/materials_service.dart';
import '../domain/stock_check.dart';

/// Parts used on a job: quantities, billable flag, prices and van stock hints.
class MaterialsScreen extends ConsumerWidget {
  const MaterialsScreen({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(orderProvider(orderId));
    final config = ref.watch(configProvider);
    final locale = ref.watch(localeProvider).languageCode;
    return async.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(message: '$e')),
      data: (order) {
        if (order == null) return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.search_off, title: l10n.jobNotFound));
        final editable = config.features.allowAddProducts && order.state != OrderState.cancelled && !order.isOffer;
        final total = order.materials.fold<double>(0, (s, m) => s + m.subtotal);
        return Scaffold(
          appBar: AppBar(title: Text(l10n.materials, style: const TextStyle(fontWeight: FontWeight.w800))),
          body: order.materials.isEmpty
              ? EmptyState(icon: Icons.build_circle_outlined, title: l10n.noMaterials, message: editable ? l10n.noMaterialsHint : null)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: order.materials.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _LineCard(order: order, line: order.materials[i], editable: editable && !order.materials[i].consumed),
                ),
          bottomNavigationBar: Material(
            elevation: 8,
            color: Theme.of(context).colorScheme.surface,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (config.features.showPrices && order.materials.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text(l10n.materialsTotal, style: Theme.of(context).textTheme.titleMedium),
                        Text(Fmt.money(total, config.currency, locale: locale), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                      ]),
                    ),
                  if (editable)
                    Row(children: [
                      Expanded(
                        child: SizedBox(
                          height: 60,
                          child: FilledButton.icon(
                            onPressed: () => context.push('/job/$orderId/materials/scan'),
                            icon: const Icon(Icons.qr_code_scanner),
                            label: Text(l10n.scan),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 60,
                          child: FilledButton.tonalIcon(
                            onPressed: () => context.push('/job/$orderId/materials/add'),
                            icon: const Icon(Icons.search),
                            label: Text(l10n.searchParts),
                          ),
                        ),
                      ),
                    ]),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LineCard extends ConsumerWidget {
  const _LineCard({required this.order, required this.line, required this.editable});

  final Order order;
  final OrderMaterial line;
  final bool editable;

  Future<void> _setQty(BuildContext context, WidgetRef ref, double qty) async {
    final outcome = await ref.read(materialsServiceProvider).setQty(order, line, qty);
    if (outcome.result == AddResult.blockedByStock && context.mounted) {
      showSnack(context, context.l10n.stockBlocked(Fmt.qty(outcome.stock?.available ?? 0)), error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final config = ref.watch(configProvider);
    final locale = ref.watch(localeProvider).languageCode;
    final stockAsync = ref.watch(_stockProvider((order.id, line.productId, line.qty)));
    final StockCheck? stock = stockAsync.value;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(line.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                if (line.defaultCode.isNotEmpty && !line.name.contains(line.defaultCode)) Text(line.defaultCode, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ]),
            ),
            if (editable)
              IconButton(
                tooltip: l10n.delete,
                icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                onPressed: () => ref.read(jobActionsProvider).removeMaterial(order.id, line),
              ),
            if (line.consumed) Chip(label: Text(l10n.consumed)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            _Stepper(
              qty: line.qty,
              locale: locale,
              enabled: editable,
              onChanged: (q) => _setQty(context, ref, q),
            ),
            const Spacer(),
            if (config.features.showPrices)
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                InkWell(
                  onTap: editable && config.features.allowEditPrice ? () => _editPrice(context, ref) : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('${Fmt.money(line.unitPrice, config.currency, locale: locale)} / ${line.uom.isEmpty ? l10n.unit : line.uom}', style: theme.textTheme.bodySmall),
                      if (editable && config.features.allowEditPrice) const Padding(padding: EdgeInsetsDirectional.only(start: 4), child: Icon(Icons.edit, size: 14)),
                    ]),
                  ),
                ),
                Text(Fmt.money(line.subtotal, config.currency, locale: locale), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              ]),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(
              child: SwitchListTile(
                value: line.billable,
                onChanged: editable ? (v) => ref.read(jobActionsProvider).saveMaterial(order.id, line.copyWith(billable: v)) : null,
                title: Text(l10n.billable, style: theme.textTheme.bodyMedium),
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ]),
          if (stock != null && stock.available != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: (stock.wouldGoNegative ? theme.colorScheme.error : theme.colorScheme.primary).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(stock.wouldGoNegative ? Icons.warning_amber_rounded : Icons.local_shipping_outlined, size: 16, color: stock.wouldGoNegative ? theme.colorScheme.error : theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  stock.wouldGoNegative ? l10n.vanStockNegative(Fmt.qty(stock.available!, locale: locale)) : l10n.vanStock(Fmt.qty(stock.available!, locale: locale)),
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: stock.wouldGoNegative ? theme.colorScheme.error : theme.colorScheme.primary),
                ),
              ]),
            ),
        ]),
      ),
    );
  }

  Future<void> _editPrice(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(text: line.unitPrice.toString());
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.unitPrice),
        content: TextField(controller: controller, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, double.tryParse(controller.text.replaceAll(',', '.'))), child: Text(context.l10n.save)),
        ],
      ),
    );
    if (value != null) ref.read(jobActionsProvider).saveMaterial(order.id, line.copyWith(unitPrice: value));
  }
}

final _stockProvider = FutureProvider.family<StockCheck?, (int, int, double)>((ref, key) async {
  final (orderId, productId, qty) = key;
  final catalog = ref.watch(catalogRepositoryProvider);
  final product = await catalog.byId(productId);
  if (product == null || product.vanQty == null) return null;
  final reserved = await catalog.reservedElsewhere(productId, excludeOrderId: orderId);
  return StockCheck.of(vanQty: product.vanQty, reservedElsewhere: reserved, requested: qty);
});

class _Stepper extends StatelessWidget {
  const _Stepper({required this.qty, required this.locale, required this.enabled, required this.onChanged});

  final double qty;
  final String locale;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(14)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
          iconSize: 28,
          constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
          onPressed: enabled ? () => onChanged(qty - 1) : null,
          icon: Icon(qty <= 1 ? Icons.delete_outline : Icons.remove),
        ),
        InkWell(
          onTap: enabled ? () => _type(context) : null,
          child: Container(
            constraints: const BoxConstraints(minWidth: 44),
            alignment: Alignment.center,
            child: Text(Fmt.qty(qty, locale: locale), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          ),
        ),
        IconButton(
          iconSize: 28,
          constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
          onPressed: enabled ? () => onChanged(qty + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ]),
    );
  }

  Future<void> _type(BuildContext context) async {
    final controller = TextEditingController(text: Fmt.qty(qty));
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.quantity),
        content: TextField(controller: controller, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, double.tryParse(controller.text.replaceAll(',', '.'))), child: Text(context.l10n.save)),
        ],
      ),
    );
    if (value != null) onChanged(value);
  }
}
