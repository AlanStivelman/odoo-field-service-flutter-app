import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/service_providers.dart';
import '../../orders/models/order.dart';
import '../../tracking/domain/tracking_policy.dart';
import '../models/job_buckets.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String value) => state = value;
}

/// Text typed in the search field of the jobs screen.
final jobSearchProvider = NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

final jobBucketsProvider = Provider<JobBuckets>((ref) {
  final orders = ref.watch(myOrdersProvider).value ?? const <Order>[];
  return JobBuckets.from(orders, query: ref.watch(jobSearchProvider));
});

/// Offers filtered by the search text, nearest first.
final filteredOffersProvider = Provider<List<Order>>((ref) {
  final offers = [...(ref.watch(offersProvider).value ?? const <Order>[])];
  final q = ref.watch(jobSearchProvider).trim().toLowerCase();
  final list = q.isEmpty
      ? offers
      : offers.where((o) => [o.name, o.customer?.name ?? '', o.address.display, o.serviceType?.name ?? ''].any((s) => s.toLowerCase().contains(q))).toList();
  list.sort((a, b) => (a.distanceKm ?? 1e9).compareTo(b.distanceKm ?? 1e9));
  return list;
});

/// Where the technician is (last known fix); used for distances and "Navigate".
class MyPositionNotifier extends Notifier<Fix?> {
  @override
  Fix? build() {
    final location = ref.watch(locationSourceProvider);
    ref.listen(trackingStateProvider, (_, next) {
      final fix = next.value?.lastFix;
      if (fix != null) state = fix;
    });
    return location.lastFix;
  }

  /// Reads a position now (asks for the permission only when it was granted before; see the tracking rationale for the prompt).
  Future<void> refresh() async {
    final fix = await ref.read(locationSourceProvider).currentFix();
    if (fix != null) state = fix;
  }
}

final myPositionProvider = NotifierProvider<MyPositionNotifier, Fix?>(MyPositionNotifier.new);
