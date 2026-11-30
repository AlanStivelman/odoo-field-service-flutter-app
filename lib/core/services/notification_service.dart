import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Local notifications (arrival prompts and pushes received while the app is open).
/// A tap is reported through [taps] with the payload, which is `order:<id>` for a job.
class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin]) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String channelJobs = 'jobs';
  static const String channelGeofence = 'geofence';

  final FlutterLocalNotificationsPlugin _plugin;
  final _taps = StreamController<String>.broadcast();
  bool _initialized = false;

  Stream<String> get taps => _taps.stream;
  bool get isInitialized => _initialized;

  /// Notification that launched the app, if any (read once).
  String? launchPayload;

  Future<void> init({String jobsChannelName = 'Jobs', String geofenceChannelName = 'Arrival'}) async {
    if (_initialized) return;
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (r) {
          final payload = r.payload;
          if (payload != null && payload.isNotEmpty) _taps.add(payload);
        },
      );
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await android?.createNotificationChannel(AndroidNotificationChannel(channelJobs, jobsChannelName, importance: Importance.high));
      await android?.createNotificationChannel(AndroidNotificationChannel(channelGeofence, geofenceChannelName, importance: Importance.high));
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) launchPayload = launch?.notificationResponse?.payload;
      _initialized = true;
    } catch (e) {
      debugPrint('Local notifications are not available: $e');
    }
  }

  /// Asks for the notification permission (iOS, Android 13+). Returns true when allowed.
  Future<bool> requestPermission() async {
    try {
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) return await android.requestNotificationsPermission() ?? false;
    } catch (_) {}
    return false;
  }

  Future<void> show({required int id, required String title, required String body, String? payload, String channel = channelJobs}) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel,
            channel == channelGeofence ? 'Arrival' : 'Jobs',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true, presentBadge: false),
        ),
      );
    } catch (e) {
      debugPrint('Could not show a notification: $e');
    }
  }

  Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (_) {}
  }

  void dispose() => _taps.close();

  /// Id used for the arrival prompt of an order.
  static int arrivalId(int orderId) => 100000 + orderId.abs();
}
