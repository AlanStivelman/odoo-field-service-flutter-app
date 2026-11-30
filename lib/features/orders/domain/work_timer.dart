import '../models/order.dart';
import '../models/order_state.dart';

/// Result of [WorkTimer.compute].
class WorkTime {
  const WorkTime({this.workedSeconds = 0, this.pausedSeconds = 0, this.running = false, this.runningSince});

  final int workedSeconds;
  final int pausedSeconds;
  final bool running;
  final DateTime? runningSince;

  Duration get worked => Duration(seconds: workedSeconds);
}

/// Computes the worked time of an order from its events (or time logs). It never relies on a counter, so it
/// is exact offline, after an app restart and when the server catches up later.
///
/// Rules (same as the server): time counts while the order is `in_progress`; `on_hold` is a pause; every other
/// state is neither. Local (not yet acknowledged) events are part of [events], so a pause pressed offline
/// stops the clock immediately.
class WorkTimer {
  const WorkTimer._();

  static WorkTime compute({
    required List<OrderEvent> events,
    List<TimeLog> timeLogs = const [],
    TimerInfo? serverTimer,
    required DateTime now,
  }) {
    // Nothing pending on this phone: the server's own time logs / timer are the truth (they also know about hold
    // reasons that keep the clock running). Local (not yet acknowledged) events extend or override them.
    final hasLocal = events.any((e) => e.local);
    final serverKnows = timeLogs.isNotEmpty || (serverTimer != null && (serverTimer.running || serverTimer.workedSeconds > 0));
    if (!hasLocal && serverKnows) {
      if (timeLogs.isNotEmpty) return _fromLogs(timeLogs, now.toUtc());
      return _fromServerTimer(serverTimer!, now.toUtc());
    }
    final sorted = [...events]..sort((a, b) => a.at.compareTo(b.at));
    final usable = sorted.any((e) => e.to == OrderState.inProgress.code);
    if (usable) return _fromEvents(sorted, now.toUtc());

    if (timeLogs.isNotEmpty) return _fromLogs(timeLogs, now.toUtc());

    return _fromServerTimer(serverTimer ?? const TimerInfo(), now.toUtc());
  }

  static WorkTime _fromServerTimer(TimerInfo t, DateTime now) {
    var worked = t.workedSeconds;
    if (t.running && t.runningSince != null) worked += _positive(now.difference(t.runningSince!).inSeconds);
    return WorkTime(workedSeconds: worked, running: t.running, runningSince: t.running ? t.runningSince : null);
  }

  static WorkTime _fromEvents(List<OrderEvent> sorted, DateTime now) {
    var worked = 0;
    var paused = 0;
    DateTime? runningSince;
    for (var i = 0; i < sorted.length; i++) {
      final e = sorted[i];
      final start = e.at.isAfter(now) ? now : e.at;
      final nextAt = i + 1 < sorted.length ? sorted[i + 1].at : now;
      final end = nextAt.isAfter(now) ? now : nextAt;
      final seconds = _positive(end.difference(start).inSeconds);
      if (e.to == OrderState.inProgress.code) {
        worked += seconds;
        if (i + 1 == sorted.length) runningSince = start;
      } else if (e.to == OrderState.onHold.code) {
        paused += seconds;
      }
    }
    return WorkTime(workedSeconds: worked, pausedSeconds: paused, running: runningSince != null, runningSince: runningSince);
  }

  static WorkTime _fromLogs(List<TimeLog> logs, DateTime now) {
    var worked = 0;
    var paused = 0;
    DateTime? runningSince;
    for (final l in logs) {
      var seconds = l.seconds;
      if (l.endedAt == null && l.startedAt != null) {
        seconds = _positive(now.difference(l.startedAt!).inSeconds);
        if (l.kind == 'work') runningSince = l.startedAt;
      }
      if (l.kind == 'work') {
        worked += seconds;
      } else if (l.kind == 'pause') {
        paused += seconds;
      }
    }
    return WorkTime(workedSeconds: worked, pausedSeconds: paused, running: runningSince != null, runningSince: runningSince);
  }

  static int _positive(int v) => v < 0 ? 0 : v;
}
