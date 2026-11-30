import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/providers.dart';
import '../../../core/service_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/snack.dart';
import '../../../core/widgets/state_views.dart';
import '../../session/providers/session_provider.dart';
import '../data/materials_service.dart';
import '../models/product.dart';

/// Search the offline catalog by name, code or barcode and add parts with one tap.
class ProductSearchScreen extends ConsumerStatefulWidget {
  const ProductSearchScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<ProductSearchScreen> createState() => _ProductSearchScreenState();
}

class _ProductSearchScreenState extends ConsumerState<ProductSearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<Product> _results = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () => _search(value));
  }

  Future<void> _search(String q) async {
    final results = await ref.read(catalogRepositoryProvider).search(q, limit: 60);
    if (!mounted) return;
    setState(() {
      _results = results;
      _loading = false;
    });
  }

  Future<void> _add(Product p) async {
    final l10n = context.l10n;
    final order = await ref.read(orderRepositoryProvider).getOrder(widget.orderId);
    if (order == null) return;
    final outcome = await ref.read(materialsServiceProvider).add(order, p);
    if (!mounted) return;
    if (outcome.result == AddResult.blockedByStock) {
      showSnack(context, l10n.stockBlocked(Fmt.qty(outcome.stock?.available ?? 0)), error: true);
    } else if (outcome.ok) {
      showSnack(context, l10n.partAdded(p.name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final config = ref.watch(configProvider);
    final order = ref.watch(orderProvider(widget.orderId)).value;
    final onOrder = <int, double>{for (final m in order?.materials ?? const []) m.productId: m.qty};

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onChanged,
          decoration: InputDecoration(hintText: l10n.searchPartsHint, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, filled: false),
        ),
      ),
      body: _loading
          ? const LoadingView()
          : _results.isEmpty
              ? EmptyState(icon: Icons.search_off, title: l10n.noPartsFound, message: l10n.noPartsFoundHint)
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: _results.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final p = _results[i];
                    final qty = onOrder[p.id];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Wrap(spacing: 12, children: [
                        if (p.defaultCode.isNotEmpty) Text(p.defaultCode),
                        if (p.vanQty != null)
                          Text(l10n.vanStock(Fmt.qty(p.vanQty!, locale: locale)), style: TextStyle(color: p.vanQty! <= 0 ? theme.colorScheme.error : theme.colorScheme.primary, fontWeight: FontWeight.w600)),
                        if (config.features.showPrices) Text(Fmt.money(p.price, config.currency, locale: locale)),
                      ]),
                      trailing: qty != null
                          ? Badge(label: Text(Fmt.qty(qty, locale: locale)), child: const Icon(Icons.add_circle, size: 36))
                          : const Icon(Icons.add_circle_outline, size: 36),
                      onTap: () => _add(p),
                    );
                  },
                ),
    );
  }
}
