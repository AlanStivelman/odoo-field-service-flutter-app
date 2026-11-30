import 'package:flutter_test/flutter_test.dart';
import 'package:taqnix_fsm_app/features/orders/domain/work_timer.dart';
import 'package:taqnix_fsm_app/features/orders/models/order.dart';

OrderEvent _e(String from, String to, String at) => OrderEvent(uuid: '$to$at', from: from, to: to, at: DateTime.parse(at));

void main() {
  final t0 = DateTime.utc(2026, 10, 26, 9, 0, 0);

  test('running: counts from the moment work started', () {
    final events = [_e('arrived', 'in_progress', '2026-10-26T09:00:00Z')];
    final r = WorkTimer.compute(events: events, now: t0.add(const Duration(minutes: 25, seconds: 10)));
    expect(r.workedSeconds, 25 * 60 + 10);
    expect(r.running, isTrue);
    expect(r.runningSince, t0);
    expect(r.pausedSeconds, 0);
  });

  test('pauses stop the clock and are counted separately', () {
    final events = [
      _e('arrived', 'in_progress', '2026-10-26T09:00:00Z'),
      _e('in_progress', 'on_hold', '2026-10-26T09:30:00Z'),
      _e('on_hold', 'in_progress', '2026-10-26T09:45:00Z'),
      _e('in_progress', 'on_hold', '2026-10-26T10:15:00Z'),
    ];
    final r = WorkTimer.compute(events: events, now: DateTime.utc(2026, 10, 26, 10, 20));
    expect(r.workedSeconds, 30 * 60 + 30 * 60);
    expect(r.pausedSeconds, 15 * 60 + 5 * 60);
    expect(r.running, isFalse);
  });

  test('completed order: time stops at the completion event', () {
    final events = [
      _e('arrived', 'in_progress', '2026-10-26T09:00:00Z'),
      _e('in_progress', 'completed', '2026-10-26T10:00:00Z'),
    ];
    final r = WorkTimer.compute(events: events, now: DateTime.utc(2026, 10, 27));
    expect(r.workedSeconds, 3600);
    expect(r.running, isFalse);
  });

  test('events are sorted by time, so offline events of any insertion order work', () {
    final events = [
      _e('in_progress', 'on_hold', '2026-10-26T09:30:00Z'),
      _e('arrived', 'in_progress', '2026-10-26T09:00:00Z'),
    ];
    final r = WorkTimer.compute(events: events, now: DateTime.utc(2026, 10, 26, 12));
    expect(r.workedSeconds, 1800);
  });

  test('a restart gives the same answer: the result depends only on events and now', () {
    final events = [_e('arrived', 'in_progress', '2026-10-26T09:00:00Z')];
    final a = WorkTimer.compute(events: events, now: DateTime.utc(2026, 10, 26, 9, 10));
    final b = WorkTimer.compute(events: events, now: DateTime.utc(2026, 10, 26, 9, 10));
    expect(a.workedSeconds, b.workedSeconds);
  });

  test('an event in the future (clock skew) never makes time negative', () {
    final events = [_e('arrived', 'in_progress', '2026-10-26T09:05:00Z')];
    final r = WorkTimer.compute(events: events, now: t0);
    expect(r.workedSeconds, 0);
  });

  test('without events the time logs are used (open log runs until now)', () {
    final logs = [
      TimeLog(uuid: '1', kind: 'work', startedAt: t0, endedAt: t0.add(const Duration(minutes: 30)), seconds: 1800),
      TimeLog(uuid: '2', kind: 'pause', startedAt: t0.add(const Duration(minutes: 30)), endedAt: t0.add(const Duration(minutes: 40)), seconds: 600),
      TimeLog(uuid: '3', kind: 'work', startedAt: t0.add(const Duration(minutes: 40))),
    ];
    final r = WorkTimer.compute(events: const [], timeLogs: logs, now: t0.add(const Duration(minutes: 50)));
    expect(r.workedSeconds, 1800 + 600);
    expect(r.pausedSeconds, 600);
    expect(r.running, isTrue);
  });

  test('without events and logs the server timer is used', () {
    final timer = TimerInfo(running: true, workedSeconds: 600, runningSince: t0);
    final r = WorkTimer.compute(events: const [], serverTimer: timer, now: t0.add(const Duration(minutes: 5)));
    expect(r.workedSeconds, 900);
    expect(r.running, isTrue);
    final stopped = WorkTimer.compute(events: const [], serverTimer: const TimerInfo(workedSeconds: 120), now: t0);
    expect(stopped.workedSeconds, 120);
    expect(stopped.running, isFalse);
  });

  test('with nothing pending the server time logs win over events (hold reasons that keep the clock running)', () {
    final events = [
      _e('arrived', 'in_progress', '2026-10-26T09:00:00Z'),
      _e('in_progress', 'on_hold', '2026-10-26T09:30:00Z'),
    ];
    final logs = [TimeLog(uuid: 'w', kind: 'work', startedAt: t0, endedAt: t0.add(const Duration(minutes: 50)), seconds: 3000)];
    final r = WorkTimer.compute(events: events, timeLogs: logs, now: t0.add(const Duration(hours: 1)));
    expect(r.workedSeconds, 3000);
  });

  test('a pending local event makes the event timeline win again', () {
    final events = [
      _e('arrived', 'in_progress', '2026-10-26T09:00:00Z'),
      OrderEvent(uuid: 'loc', from: 'in_progress', to: 'on_hold', at: t0.add(const Duration(minutes: 30)), local: true),
    ];
    final logs = [TimeLog(uuid: 'w', kind: 'work', startedAt: t0, endedAt: null)];
    final r = WorkTimer.compute(events: events, timeLogs: logs, now: t0.add(const Duration(hours: 1)));
    expect(r.workedSeconds, 1800);
    expect(r.running, isFalse);
  });

  test('local pause pressed offline stops the clock at once', () {
    final events = [
      _e('arrived', 'in_progress', '2026-10-26T09:00:00Z'),
      OrderEvent(uuid: 'local', from: 'in_progress', to: 'on_hold', at: pauseAt, local: true),
    ];
    final r = WorkTimer.compute(events: events, now: DateTime.utc(2026, 10, 26, 11));
    expect(r.workedSeconds, 20 * 60);
    expect(r.running, isFalse);
  });
}

final pauseAt = DateTime.utc(2026, 10, 26, 9, 20);
