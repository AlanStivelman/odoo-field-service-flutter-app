import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/service_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/order_widgets.dart';
import '../../../core/widgets/snack.dart';
import '../../../core/widgets/state_views.dart';
import '../../orders/models/order.dart';
import '../../orders/models/order_state.dart';
import '../../session/providers/session_provider.dart';
import '../../sync/widgets/sync_status_chip.dart';
import '../providers/jobs_providers.dart';
import '../widgets/job_card.dart';

/// Home: Today / Upcoming / Offers / History.
class JobsScreen extends ConsumerStatefulWidget {
  const JobsScreen({super.key});

  @override
  ConsumerState<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends ConsumerState<JobsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);
  final _searchController = TextEditingController();
  bool _searching = false;

  @override
  void dispose() {
    _tabs.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _searchController.clear();
        ref.read(jobSearchProvider.notifier).set('');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final buckets = ref.watch(jobBucketsProvider);
    final offers = ref.watch(filteredOffersProvider);
    final canCreate = ref.watch(configProvider).features.allowCreateOrders;

    Widget tab(String label, int count) => Tab(
          height: 48,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(10)),
                child: Text('$count', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onPrimaryContainer)),
              ),
            ],
          ]),
        );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(hintText: l10n.searchJobs, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, filled: false),
                onChanged: (v) => ref.read(jobSearchProvider.notifier).set(v),
              )
            : Row(children: [
                Flexible(child: Text(l10n.myJobs, style: const TextStyle(fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 10),
                const Flexible(child: SyncStatusChip()),
              ]),
        actions: [
          IconButton(tooltip: l10n.search, icon: Icon(_searching ? Icons.close : Icons.search), onPressed: _toggleSearch),
          IconButton(tooltip: l10n.settings, icon: const Icon(Icons.settings_outlined), onPressed: () => context.push('/settings')),
        ],
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: [
            tab(l10n.tabToday, buckets.today.length),
            tab(l10n.tabUpcoming, buckets.upcoming.length),
            tab(l10n.tabOffers, offers.length),
            tab(l10n.tabHistory, 0),
          ],
        ),
      ),
      floatingActionButton: canCreate
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/create-order'),
              icon: const Icon(Icons.add),
              label: Text(l10n.newJob),
            )
          : null,
      body: TabBarView(
        controller: _tabs,
        children: [
          _JobList(orders: buckets.today, empty: _Empty.today, grouped: true),
          _JobList(orders: buckets.upcoming, empty: _Empty.upcoming),
          const _OffersList(),
          _JobList(orders: buckets.history, empty: _Empty.history),
        ],
      ),
    );
  }
}

enum _Empty { today, upcoming, history }

Future<void> _refresh(WidgetRef ref, BuildContext context) async {
  final report = await ref.read(syncControllerProvider).syncNow(includeCatalog: true, force: true);
  if (!context.mounted) return;
  if (report.offline) showSnack(context, context.l10n.offlineRefreshHint);
}

class _JobList extends ConsumerWidget {
  const _JobList({required this.orders, required this.empty, this.grouped = false});

  final List<Order> orders;
  final _Empty empty;
  final bool grouped;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final loading = ref.watch(myOrdersProvider).isLoading;
    if (loading) return const LoadingView();
    final items = <Widget>[];
    if (grouped) {
      OrderState? last;
      for (final o in orders) {
        if (o.state != last) {
          last = o.state;
          items.add(_GroupHeader(stateLabel(l10n, o.state), orders.where((x) => x.state == o.state).length));
        }
        items.add(_card(context, o));
      }
    } else {
      for (final o in orders) {
        items.add(_card(context, o));
      }
    }
    return RefreshIndicator(
      onRefresh: () => _refresh(ref, context),
      child: items.isEmpty
          ? LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(height: c.maxHeight, child: _emptyState(l10n)),
              ),
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => items[i],
            ),
    );
  }

  Widget _card(BuildContext context, Order o) => JobCard(order: o, onTap: () => context.push('/job/${o.id}'));

  Widget _emptyState(AppLocalizations l10n) => switch (empty) {
        _Empty.today => EmptyState(icon: Icons.task_alt, title: l10n.emptyTodayTitle, message: l10n.emptyTodayMessage),
        _Empty.upcoming => EmptyState(icon: Icons.event_available_outlined, title: l10n.emptyUpcomingTitle, message: l10n.emptyUpcomingMessage),
        _Empty.history => EmptyState(icon: Icons.history, title: l10n.emptyHistoryTitle, message: l10n.emptyHistoryMessage),
      };
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.title, this.count);
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text('$title  ·  $count', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
    );
  }
}

class _OffersList extends ConsumerWidget {
  const _OffersList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(localeProvider).languageCode;
    final offers = ref.watch(filteredOffersProvider);
    if (ref.watch(offersProvider).isLoading) return const LoadingView();
    return RefreshIndicator(
      onRefresh: () => _refresh(ref, context),
      child: offers.isEmpty
          ? LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(height: c.maxHeight, child: EmptyState(icon: Icons.inbox_outlined, title: l10n.emptyOffersTitle, message: l10n.emptyOffersMessage)),
              ),
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: offers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final o = offers[i];
                final until = o.offeredUntil;
                return JobCard(
                  order: o,
                  showState: false,
                  onTap: () => context.push('/job/${o.id}'),
                  trailing: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Icon(o.assignmentMode == 'nearby' ? Icons.my_location : Icons.groups_outlined, size: 16, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 6),
                      Text(o.assignmentMode == 'nearby' ? l10n.offerNearby : l10n.offerPool, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                      if (until != null) ...[
                        const SizedBox(width: 10),
                        Flexible(child: Text(l10n.offerEndsAt(Fmt.time(until, locale)), style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis)),
                      ],
                    ]),
                    const SizedBox(height: 10),
                    _AcceptButton(order: o),
                  ]),
                );
              },
            ),
    );
  }
}

class _AcceptButton extends ConsumerWidget {
  const _AcceptButton({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (order.claimPending) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton.tonalIcon(
          onPressed: null,
          icon: const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5)),
          label: Text(l10n.waitingForServer),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton.icon(
        onPressed: () => ref.read(jobActionsProvider).claim(order),
        icon: const Icon(Icons.check_circle_outline),
        label: Text(l10n.acceptJob),
      ),
    );
  }
}
