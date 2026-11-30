import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// What kind of network the phone currently has.
enum NetworkKind { wifi, cellular, ethernet, none, unknown }

extension NetworkKindX on NetworkKind {
  /// Value used by the tracking API (`wifi`, `cellular`, `ethernet`, `none`, `unknown`).
  String get apiName => name;
}

/// Connectivity state plus a debug-only "simulate offline" switch (Settings), which makes every API request fail
/// like a lost connection while the phone stays online.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity}) : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final _controller = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _hasNetwork = true;
  bool _simulatedOffline = false;
  NetworkKind _kind = NetworkKind.unknown;

  /// True when requests are expected to work.
  bool get isOnline => _hasNetwork && !_simulatedOffline;
  bool get simulatedOffline => _simulatedOffline;
  NetworkKind get kind => _simulatedOffline ? NetworkKind.none : _kind;

  /// Emits every time [isOnline] changes.
  Stream<bool> get onlineChanges => _controller.stream;

  Future<void> start() async {
    _apply(await _connectivity.checkConnectivity());
    _subscription ??= _connectivity.onConnectivityChanged.listen(_apply);
  }

  void _apply(List<ConnectivityResult> results) {
    final before = isOnline;
    _kind = _kindOf(results);
    _hasNetwork = _kind != NetworkKind.none;
    if (before != isOnline) _controller.add(isOnline);
  }

  static NetworkKind _kindOf(List<ConnectivityResult> r) {
    if (r.isEmpty || r.every((e) => e == ConnectivityResult.none)) return NetworkKind.none;
    if (r.contains(ConnectivityResult.wifi)) return NetworkKind.wifi;
    if (r.contains(ConnectivityResult.ethernet)) return NetworkKind.ethernet;
    if (r.contains(ConnectivityResult.mobile)) return NetworkKind.cellular;
    return NetworkKind.unknown;
  }

  /// Debug helper: pretend there is no network.
  void setSimulatedOffline(bool value) {
    if (!kDebugMode && value) return;
    final before = isOnline;
    _simulatedOffline = value;
    if (before != isOnline) _controller.add(isOnline);
  }

  void dispose() {
    _subscription?.cancel();
    _controller.close();
  }
}
