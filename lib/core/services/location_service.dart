import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../features/tracking/domain/tracking_policy.dart';
import '../constants/app_config.dart';

enum LocationAccess {
  /// No permission yet (can be requested).
  notDetermined,
  denied,
  deniedForever,

  /// Only while the app is open.
  whileInUse,

  /// Also in the background.
  always,

  /// The GPS switch of the phone is off.
  serviceDisabled,
}

/// Parameters of the background location stream.
class LocationStreamConfig {
  const LocationStreamConfig({
    required this.distanceFilterMeters,
    required this.interval,
    required this.notificationTitle,
    required this.notificationText,
    this.background = true,
  });

  final int distanceFilterMeters;
  final Duration interval;
  final String notificationTitle;
  final String notificationText;

  /// Keep running when the app is in the background (Android foreground service, iOS background updates).
  final bool background;
}

/// Position source. The abstract class lets tests and demos replace the GPS.
abstract class LocationSource {
  Future<LocationAccess> access();
  Future<LocationAccess> requestWhenInUse();
  Future<LocationAccess> requestAlways();
  Future<void> openSettings();

  /// A position for an action: the last known fix when it is recent, else a fresh one (5 s timeout), else the last
  /// known one however old. Null when there is no position at all.
  Future<Fix?> currentFix({Duration timeout = AppConfig.gpsFixTimeout});
  Fix? get lastFix;
  Stream<Fix> positionStream(LocationStreamConfig config);
}

/// [LocationSource] on top of the `geolocator` plugin.
class GeolocatorLocationSource implements LocationSource {
  Fix? _last;

  @override
  Fix? get lastFix => _last;

  @override
  Future<LocationAccess> access() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return LocationAccess.serviceDisabled;
      return _map(await Geolocator.checkPermission());
    } catch (_) {
      return LocationAccess.denied;
    }
  }

  LocationAccess _map(LocationPermission p) => switch (p) {
        LocationPermission.denied => LocationAccess.notDetermined,
        LocationPermission.deniedForever => LocationAccess.deniedForever,
        LocationPermission.whileInUse => LocationAccess.whileInUse,
        LocationPermission.always => LocationAccess.always,
        LocationPermission.unableToDetermine => LocationAccess.notDetermined,
      };

  @override
  Future<LocationAccess> requestWhenInUse() async {
    try {
      final current = await Geolocator.checkPermission();
      if (current == LocationPermission.denied) {
        final result = await Geolocator.requestPermission();
        return result == LocationPermission.denied ? LocationAccess.denied : _map(result);
      }
      return _map(current);
    } catch (_) {
      return LocationAccess.denied;
    }
  }

  @override
  Future<LocationAccess> requestAlways() async {
    try {
      var current = await Geolocator.checkPermission();
      if (current == LocationPermission.denied) current = await Geolocator.requestPermission();
      // The second request upgrades "while in use" to "always" (Android 10+ asks for background location, iOS shows the upgrade dialog).
      if (current == LocationPermission.whileInUse) current = await Geolocator.requestPermission();
      return current == LocationPermission.denied ? LocationAccess.denied : _map(current);
    } catch (_) {
      return LocationAccess.denied;
    }
  }

  @override
  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }

  @override
  Future<Fix?> currentFix({Duration timeout = AppConfig.gpsFixTimeout}) async {
    final recent = _last;
    if (recent != null && DateTime.now().toUtc().difference(recent.time).inSeconds < 20) return recent;
    final a = await access();
    if (a != LocationAccess.whileInUse && a != LocationAccess.always) return recent;
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: LocationAccuracy.high, timeLimit: timeout),
      ).timeout(timeout + const Duration(seconds: 1));
      return _remember(p);
    } catch (_) {
      try {
        final p = await Geolocator.getLastKnownPosition();
        if (p != null) return _remember(p);
      } catch (_) {}
      return recent;
    }
  }

  Fix _remember(Position p) {
    final fix = fromPosition(p);
    _last = fix;
    return fix;
  }

  /// Converts a plugin position to the app's [Fix].
  static Fix fromPosition(Position p) => Fix(
        lat: p.latitude,
        lng: p.longitude,
        accuracy: p.accuracy,
        speed: p.speed >= 0 ? p.speed : null,
        heading: p.heading >= 0 ? p.heading : null,
        altitude: p.altitude,
        time: p.timestamp.toUtc(),
      );

  @override
  Stream<Fix> positionStream(LocationStreamConfig config) {
    final LocationSettings settings;
    if (defaultTargetPlatform == TargetPlatform.android) {
      settings = AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: config.distanceFilterMeters,
        intervalDuration: config.interval,
        foregroundNotificationConfig: config.background
            ? ForegroundNotificationConfig(
                notificationTitle: config.notificationTitle,
                notificationText: config.notificationText,
                notificationIcon: const AndroidResource(name: 'ic_stat_location', defType: 'drawable'),
                enableWakeLock: true,
                setOngoing: true,
              )
            : null,
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      settings = AppleSettings(
        accuracy: LocationAccuracy.high,
        activityType: ActivityType.otherNavigation,
        distanceFilter: config.distanceFilterMeters,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: config.background,
        allowBackgroundLocationUpdates: config.background,
      );
    } else {
      settings = LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: config.distanceFilterMeters);
    }
    return Geolocator.getPositionStream(locationSettings: settings).map(_remember);
  }
}
