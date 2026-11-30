import '../../orders/models/order.dart';
import '../../orders/models/order_state.dart';

/// Splits my orders into the tabs of the jobs screen.
class JobBuckets {
  const JobBuckets({this.today = const [], this.upcoming = const [], this.history = const []});

  /// In progress, travelling, on hold, or scheduled for today (or overdue).
  final List<Order> today;

  /// Assigned for a later day (or without a schedule).
  final List<Order> upcoming;

  /// Completed and cancelled orders, newest first.
  final List<Order> history;

  static const _rank = {
    OrderState.inProgress: 0,
    OrderState.onHold: 1,
    OrderState.arrived: 2,
    OrderState.enRoute: 3,
    OrderState.assigned: 4,
  };

  factory JobBuckets.from(Iterable<Order> orders, {DateTime? now, String query = ''}) {
    final current = (now ?? DateTime.now());
    final endOfToday = DateTime(current.year, current.month, current.day).add(const Duration(days: 1));
    final q = query.trim().toLowerCase();
    bool matches(Order o) {
      if (q.isEmpty) return true;
      return [o.name, o.customer?.name ?? '', o.address.display, o.serviceType?.name ?? '', o.description, o.contactName]
          .any((s) => s.toLowerCase().contains(q));
    }

    final today = <Order>[];
    final upcoming = <Order>[];
    final history = <Order>[];
    for (final o in orders) {
      if (!matches(o)) continue;
      switch (o.state) {
        case OrderState.completed:
        case OrderState.cancelled:
          history.add(o);
        case OrderState.draft:
          break;
        case OrderState.assigned:
          final start = o.scheduledStart?.toLocal();
          if (start != null && !start.isBefore(endOfToday)) {
            upcoming.add(o);
          } else if (start == null) {
            upcoming.add(o);
          } else {
            today.add(o);
          }
        default:
          today.add(o);
      }
    }
    int byStart(Order a, Order b) {
      final x = a.scheduledStart, y = b.scheduledStart;
      if (x == null && y == null) return 0;
      if (x == null) return 1;
      if (y == null) return -1;
      return x.compareTo(y);
    }

    today.sort((a, b) {
      final r = (_rank[a.state] ?? 9).compareTo(_rank[b.state] ?? 9);
      if (r != 0) return r;
      final p = b.priority.compareTo(a.priority);
      return p != 0 ? p : byStart(a, b);
    });
    upcoming.sort(byStart);
    history.sort((a, b) => (b.updatedAt ?? b.scheduledStart ?? DateTime(0)).compareTo(a.updatedAt ?? a.scheduledStart ?? DateTime(0)));
    return JobBuckets(today: today, upcoming: upcoming, history: history);
  }
}
