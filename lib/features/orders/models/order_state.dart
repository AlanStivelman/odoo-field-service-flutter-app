/// Order states of API.md section 2.
enum OrderState {
  draft('draft'),
  assigned('assigned'),
  enRoute('en_route'),
  arrived('arrived'),
  inProgress('in_progress'),
  onHold('on_hold'),
  completed('completed'),
  cancelled('cancelled');

  const OrderState(this.code);

  final String code;

  static OrderState parse(String? code) {
    for (final s in values) {
      if (s.code == code) return s;
    }
    return OrderState.draft;
  }

  /// True while the technician still has work to do on the order.
  bool get isOpen => this != completed && this != cancelled && this != draft;

  /// States in which the technician is on the job (travelling, on site or working).
  bool get isActive => this == enRoute || this == arrived || this == inProgress || this == onHold;

  /// States in which the tracking service should run in "on_job" mode.
  bool get isTrackedOnJob => this == enRoute || this == arrived || this == inProgress;
}
