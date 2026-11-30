import '../../session/models/remote_config.dart';
import '../models/order.dart';
import '../models/order_state.dart';

/// What can still stop an order from being completed.
enum Requirement { signature, photosBefore, photosAfter, checklist }

/// The buttons a technician can press on an order. The UI offers only these.
enum JobAction { startTravel, arrive, startWork, pause, resume, complete, release }

/// The order state machine of API.md section 3, enforced locally so the UI offers only valid transitions and
/// works offline. The server stays the final judge (it can still reject a transition: see "Sync issues").
class OrderStateMachine {
  const OrderStateMachine._();

  static const Map<OrderState, Set<OrderState>> _technician = {
    OrderState.assigned: {OrderState.enRoute},
    OrderState.enRoute: {OrderState.arrived, OrderState.inProgress},
    OrderState.arrived: {OrderState.inProgress},
    OrderState.inProgress: {OrderState.onHold, OrderState.completed},
    OrderState.onHold: {OrderState.inProgress},
  };

  /// States from which a technician may hand the job back (`-> assigned`, only when the server allows it).
  static const Set<OrderState> _releasable = {OrderState.enRoute, OrderState.arrived, OrderState.inProgress, OrderState.onHold};

  /// True when the technician is allowed to move an order from [from] to [to].
  /// [allowRelease] is `features.allow_release`.
  static bool canTransition(OrderState from, OrderState to, {bool allowRelease = false}) {
    if (to == OrderState.assigned) return allowRelease && _releasable.contains(from);
    return _technician[from]?.contains(to) ?? false;
  }

  /// The one-tap main action for a state (null when nothing is left to do).
  static JobAction? primaryAction(OrderState state) => switch (state) {
        OrderState.assigned => JobAction.startTravel,
        OrderState.enRoute => JobAction.arrive,
        OrderState.arrived => JobAction.startWork,
        OrderState.inProgress => JobAction.complete,
        OrderState.onHold => JobAction.resume,
        _ => null,
      };

  /// All actions available in [state] (primary first).
  /// [allowRelease] (`features.allow_release`) hands back a started job, [allowDecline] (`features.allow_decline`)
  /// declines a job that is only assigned.
  static List<JobAction> actions(OrderState state, {bool allowRelease = false, bool allowDecline = false}) {
    final list = <JobAction>[];
    final primary = primaryAction(state);
    if (primary != null) list.add(primary);
    if (state == OrderState.enRoute) list.add(JobAction.startWork);
    if (state == OrderState.inProgress) list.add(JobAction.pause);
    if (allowRelease && _releasable.contains(state)) list.add(JobAction.release);
    if (allowDecline && state == OrderState.assigned) list.add(JobAction.release);
    return list;
  }

  /// Target state of an action.
  static OrderState targetOf(JobAction action) => switch (action) {
        JobAction.startTravel => OrderState.enRoute,
        JobAction.arrive => OrderState.arrived,
        JobAction.startWork || JobAction.resume => OrderState.inProgress,
        JobAction.pause => OrderState.onHold,
        JobAction.complete => OrderState.completed,
        JobAction.release => OrderState.assigned,
      };

  /// Requirements that block completion. Empty means the order may be completed.
  /// The per-order `required` flags and the global feature flags are both honoured.
  static List<Requirement> missingForCompletion(Order order, {FeaturesConfig features = const FeaturesConfig()}) {
    final missing = <Requirement>[];
    final req = order.required;
    if ((req.signature || features.signatureRequired) && order.signature == null) missing.add(Requirement.signature);
    final hasBefore = order.photos.any((p) => p.kind == 'before');
    final hasAfter = order.photos.any((p) => p.kind == 'after');
    if ((req.photosBefore || features.photosBeforeRequired) && !hasBefore) missing.add(Requirement.photosBefore);
    if ((req.photosAfter || features.photosAfterRequired) && !hasAfter) missing.add(Requirement.photosAfter);
    if (req.checklist || features.checklistRequired) {
      final marked = order.checklist.where((i) => i.required).toList();
      final mustBeDone = marked.isNotEmpty ? marked : order.checklist;
      if (mustBeDone.any((i) => !i.done)) missing.add(Requirement.checklist);
    }
    return missing;
  }

  /// Applies pending transitions [targets] in order on top of [serverState]; invalid ones are skipped.
  static OrderState replay(OrderState serverState, Iterable<OrderState> targets) {
    var current = serverState;
    for (final t in targets) {
      if (canTransition(current, t, allowRelease: true)) current = t;
    }
    return current;
  }
}
