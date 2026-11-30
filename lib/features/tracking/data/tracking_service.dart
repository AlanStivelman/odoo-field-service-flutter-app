import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/foundation.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/services/location_service.dart';
import '../../orders/models/order.dart';
import '../../orders/models/order_state.dart';
import '../../session/models/remote_config.dart';
import '../domain/geofence_tracker.dart';
import '../domain/tracking_policy.dart';
import 'tracking_repository.dart';
import 'tracking_uploader.dart';

/// Battery level and charging state (replaceable in tests).
abstract class BatteryReader {
  Future<({int? level, bool charging})> read();
}

class PluginBatteryReader implements BatteryReader {
  final Battery _battery = Battery();

  @override
  Future<({int? level, bool charging})> read() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      return (level: level < 0 ? null : level, charging: state == BatteryState.charging || state == BatteryState.full);
    } catch (_) {
      return (level: null, charging: false);
    }
  }
}

/// Why the tracking service is idle.
enum TrackingIdleReason { none, off, outsideHours, noJob, noPermission, serviceDisabled, signedOut }

class TrackingState {
  const TrackingState({
    this.running = false,
    this.recording = false,
    this.access = LocationAccess.notDetermined,
    this.lastFix,
    this.battery,
    this.charging = false,
    this.lowBattery = false,
    this.idleReason = TrackingIdleReason.off,
    this.lastRecordedAt,
    this.lastError,
  });

  /// The location stream is active.
  final bool running;

  /// Points are being stored for the server (tracking mode allows it right now).
  final bool recording;
  final LocationAccess access;
  final Fix? lastFix;
  final int? battery;
  final bool charging;
  final bool lowBattery;
  final TrackingIdleReason idleReason;
  final DateTime? lastRecordedAt;
  final String? lastError;

  TrackingState copyWith({
    bool? running,
    bool? recording,
    LocationAccess? access,
    Fix? lastFix,
    int? battery,
    bool? charging,
    bool? lowBattery,
    TrackingIdleReason? idleReason,
    DateTime? lastRecordedAt,
    String? lastError,
    bool clearError = false,
  }) =>
      TrackingState(
        running: running ?? this.running,
        recording: recording ?? this.recording,
        access: access ?? this.access,
        lastFix: lastFix ?? this.lastFix,
        battery: battery ?? this.battery,
        charging: charging ?? this.charging,
        lowBattery: lowBattery ?? this.lowBattery,
        idleReason: idleReason ?? this.idleReason,
        lastRecordedAt: lastRecordedAt ?? this.lastRecordedAt,
        lastError: clearError ? null : (lastError ?? this.lastError),
      );
}

/// The technician reached a job site (detected on the phone).
class ArrivalEvent {
  const ArrivalEvent(this.orderId, {this.fromServer = false, this.action});
  final int orderId;

  /// True when the hint came from the server (tracking-batch answer or push) instead of the on-device geofence.
  final bool fromServer;
  final GeofenceAction? action;
}

/// Background GPS tracking and offline geofencing.
///
/// * runs the position stream while `config.tracking` allows it (mode, work hours, active job) or while an order is
///   `en_route` and the geofence is on;
/// * stores a point per adaptive interval in the Drift queue and flushes the queue in batches;
/// * feeds every fix to the geofence tracker (works offline).
class TrackingService {
  TrackingService({
    required this.location,
    required this.repo,
    required this.uploader,
    required this.connectivity,
    BatteryReader? battery,
    required this.notificationTitle,
    required this.notificationText,
    this.onFix,
    DateTime Function()? clock,
  })  : battery = battery ?? PluginBatteryReader(),
        _clock = clock ?? DateTime.now;

  final LocationSource location;
  final TrackingRepository repo;
  final TrackingUploader uploader;
  final ConnectivityService connectivity;
  final BatteryReader battery;

  /// Text of the Android foreground-service notification.
  final String Function() notificationTitle;
  final String Function() notificationText;
  final DateTime Function() _clock;

  /// Called with every fix (the app keeps the last position for background syncs).
  final void Function(Fix fix)? onFix;

  final _states = StreamController<TrackingState>.broadcast();
  final _arrivals = StreamController<ArrivalEvent>.broadcast();
  final GeofenceTracker _geofence = GeofenceTracker();

  TrackingConfig _tracking = const TrackingConfig();
  List<Order> _active = const [];
  bool _signedIn = false;

  TrackingState _state = const TrackingState();
  StreamSubscription<Fix>? _sub;
  String? _streamKey;
  Timer? _timer;
  Fix? _lastRecorded;
  DateTime? _lastFlush;
  bool _disposed = false;

  TrackingState get state => _state;
  Stream<TrackingState> get states => _states.stream;

  /// Arrival detected on the device (geofence). Server hints are added with [reportServerHint].
  Stream<ArrivalEvent> get arrivals => _arrivals.stream;

  void _emit(TrackingState s) {
    _state = s;
    if (!_disposed && !_states.isClosed) _states.add(s);
  }

  /// Call whenever the configuration, the active orders or the sign-in state change.
  Future<void> update({
    required bool signedIn,
    required TrackingConfig tracking,
    required GeofenceConfig geofence,
    required List<Order> activeOrders,
  }) async {
    _signedIn = signedIn;
    _tracking = tracking;
    _active = activeOrders;
    final targets = geofence.enabled
        ? activeOrders
            .where((o) => o.state == OrderState.enRoute && o.hasLocation)
            .map((o) => GeofenceTarget(orderId: o.id, lat: o.latitude!, lng: o.longitude!, radiusMeters: o.geofenceRadiusM))
            .toList()
        : <GeofenceTarget>[];
    _geofence.setTargets(targets, geofence);
    await _reconcile();
  }

  bool get _hasActiveJob => _active.any((o) => o.state.isTrackedOnJob);

  Future<void> _reconcile() async {
    if (_disposed) return;
    final now = _clock();
    final policy = TrackingPolicy(_tracking);
    final wantRecord = _signedIn && policy.shouldRun(hasActiveJob: _hasActiveJob, now: now);
    final wantGeofence = _signedIn && _geofence.watched.isNotEmpty;

    if (!wantRecord && !wantGeofence) {
      await _stop(reason: !_signedIn
          ? TrackingIdleReason.signedOut
          : _tracking.mode == TrackingMode.off
              ? TrackingIdleReason.off
              : _tracking.mode == TrackingMode.onJob
                  ? TrackingIdleReason.noJob
                  : TrackingIdleReason.outsideHours);
      return;
    }

    final access = await location.access();
    if (access != LocationAccess.whileInUse && access != LocationAccess.always) {
      await _stop(
        reason: access == LocationAccess.serviceDisabled ? TrackingIdleReason.serviceDisabled : TrackingIdleReason.noPermission,
        access: access,
      );
      return;
    }

    final streamConfig = LocationStreamConfig(
      distanceFilterMeters: _tracking.distanceFilterMeters,
      interval: Duration(seconds: _tracking.intervalMovingSeconds),
      notificationTitle: notificationTitle(),
      notificationText: notificationText(),
      background: wantRecord || wantGeofence,
    );
    final key = '${streamConfig.distanceFilterMeters}|${streamConfig.interval.inSeconds}|${streamConfig.background}';
    if (_sub == null || _streamKey != key) {
      await _sub?.cancel();
      _streamKey = key;
      _sub = location.positionStream(streamConfig).listen(
            _onFix,
            onError: (Object e) {
              debugPrint('[tracking] location error: $e');
              _emit(_state.copyWith(lastError: e.toString()));
            },
          );
    }
    _timer ??= Timer.periodic(const Duration(seconds: 15), (_) => _tick());
    _emit(_state.copyWith(running: true, recording: wantRecord, access: access, idleReason: TrackingIdleReason.none, clearError: true));
  }

  Future<void> _stop({required TrackingIdleReason reason, LocationAccess? access}) async {
    await _sub?.cancel();
    _sub = null;
    _streamKey = null;
    _timer?.cancel();
    _timer = null;
    _lastRecorded = null;
    _emit(_state.copyWith(running: false, recording: false, idleReason: reason, access: access ?? _state.access));
  }

  Future<void> _onFix(Fix fix) async {
    if (_disposed) return;
    _emit(_state.copyWith(lastFix: fix));
    onFix?.call(fix);
    // 1. Geofence (always, offline too).
    for (final id in _geofence.onFix(fix)) {
      _arrivals.add(ArrivalEvent(id));
    }
    // 2. Tracking point.
    if (_state.recording) await _maybeRecord(fix);
  }

  Future<void> _maybeRecord(Fix fix, {bool force = false}) async {
    final bat = await battery.read();
    final policy = TrackingPolicy(_tracking);
    if (!force && !policy.shouldRecord(last: _lastRecorded, fix: fix, batteryPercent: bat.level, charging: bat.charging)) {
      _emit(_state.copyWith(battery: bat.level, charging: bat.charging, lowBattery: policy.isLowBattery(batteryPercent: bat.level, charging: bat.charging)));
      return;
    }
    final moving = policy.isMoving(fix, _lastRecorded);
    final current = _active.where((o) => o.state.isTrackedOnJob).toList();
    await repo.add(
      lat: fix.lat,
      lng: fix.lng,
      accuracy: fix.accuracy,
      speed: fix.speed,
      heading: fix.heading,
      altitude: fix.altitude,
      battery: bat.level,
      charging: bat.charging,
      network: connectivity.kind.apiName,
      orderId: current.isEmpty ? null : current.first.id,
      moving: moving,
      recordedAt: fix.time,
    );
    _lastRecorded = fix;
    _emit(_state.copyWith(
      lastRecordedAt: _clock().toUtc(),
      battery: bat.level,
      charging: bat.charging,
      lowBattery: policy.isLowBattery(batteryPercent: bat.level, charging: bat.charging),
    ));
    await _maybeFlush();
  }

  /// Every 15 s: dwell timers of the geofence, idle heartbeat points, work-hour boundaries and the periodic flush.
  Future<void> _tick() async {
    if (_disposed) return;
    for (final id in _geofence.tick(_clock().toUtc())) {
      _arrivals.add(ArrivalEvent(id));
    }
    final policy = TrackingPolicy(_tracking);
    final shouldRecord = _signedIn && policy.shouldRun(hasActiveJob: _hasActiveJob, now: _clock());
    if (shouldRecord != _state.recording) {
      await _reconcile();
    }
    if (_state.recording) {
      final last = _lastRecorded;
      final bat = await battery.read();
      final idle = policy.intervalFor(moving: false, batteryPercent: bat.level, charging: bat.charging);
      if (last == null || _clock().toUtc().difference(last.time) >= idle) {
        // The phone is still: no new fixes arrive. Store a heartbeat from the latest position.
        final fix = await location.currentFix(timeout: const Duration(seconds: 3));
        if (fix != null) {
          final stamped = Fix(
            lat: fix.lat,
            lng: fix.lng,
            accuracy: fix.accuracy,
            speed: fix.speed,
            heading: fix.heading,
            altitude: fix.altitude,
            time: _clock().toUtc(),
          );
          await _maybeRecord(stamped);
        }
      }
    }
    await _maybeFlush();
  }

  Future<void> _maybeFlush({bool force = false}) async {
    if (!connectivity.isOnline) return;
    final now = _clock();
    final count = await repo.count();
    if (count == 0) return;
    final due = _lastFlush == null || now.difference(_lastFlush!) >= const Duration(seconds: 60);
    if (!force && count < _tracking.batchSize && !due) return;
    _lastFlush = now;
    final result = await uploader.flush(batchSize: _tracking.batchSize);
    final answer = result.lastAnswer;
    if (answer?.geofenceOrderId != null) {
      reportServerHint(answer!.geofenceOrderId!, action: GeofenceActionX.parse(answer.geofenceAction ?? 'prompt'));
    }
    _emit(_state.copyWith(lastError: result.error));
  }

  /// Manual "Send now" in the diagnostics screen.
  Future<FlushResult> sendNow() async {
    final result = await uploader.flush(batchSize: _tracking.batchSize);
    final answer = result.lastAnswer;
    if (answer?.geofenceOrderId != null) {
      reportServerHint(answer!.geofenceOrderId!, action: GeofenceActionX.parse(answer.geofenceAction ?? 'prompt'));
    }
    _emit(_state.copyWith(lastError: result.error, clearError: result.error == null));
    return result;
  }

  /// The server (tracking-batch answer or `geofence_arrival` push) says the technician arrived.
  void reportServerHint(int orderId, {GeofenceAction? action}) {
    if (!_arrivals.isClosed) _arrivals.add(ArrivalEvent(orderId, fromServer: true, action: action));
  }

  /// Refreshes the permission shown in the diagnostics screen.
  Future<void> refreshAccess() async {
    final a = await location.access();
    final bat = await battery.read();
    _emit(_state.copyWith(access: a, battery: bat.level, charging: bat.charging));
  }

  Future<void> dispose() async {
    _disposed = true;
    _timer?.cancel();
    await _sub?.cancel();
    await _states.close();
    await _arrivals.close();
  }

  /// Tracking cap check helper for tests.
  @visibleForTesting
  Future<void> debugFeed(Fix fix) => _onFix(fix);

  @visibleForTesting
  int get debugQueueCap => AppConfig.trackingQueueCap;
}
