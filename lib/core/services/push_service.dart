import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../features/session/models/remote_config.dart';
import '../api/api_client.dart';
import '../api/api_exception.dart';
import 'background_sync.dart';

/// A push message reduced to what the app needs (API.md section 6).
class PushEvent {
  const PushEvent({required this.type, this.orderId, this.title, this.body, this.opened = false});

  /// `job_assigned`, `job_offered`, `job_updated`, `job_cancelled`, `geofence_arrival`, `message`.
  final String type;
  final int? orderId;
  final String? title;
  final String? body;

  /// The user tapped the notification (app opened from it).
  final bool opened;

  factory PushEvent.fromMessage(RemoteMessage m, {bool opened = false}) => PushEvent(
        type: (m.data['type'] ?? 'message').toString(),
        orderId: int.tryParse((m.data['order_id'] ?? '').toString()),
        title: m.notification?.title,
        body: m.notification?.body,
        opened: opened,
      );
}

/// Push notifications through Firebase Cloud Messaging.
///
/// Firebase is started **at run time** from `config.firebase` (nothing is compiled into the app, no
/// google-services.json / GoogleService-Info.plist). When the values are missing, wrong or Firebase cannot start,
/// the app simply runs without push and never crashes.
class PushService {
  PushService(this._api);

  final ApiClient _api;
  final _events = StreamController<PushEvent>.broadcast();
  bool _started = false;
  bool _ready = false;
  String? _token;

  bool get isReady => _ready;
  String? get token => _token;
  Stream<PushEvent> get events => _events.stream;

  /// Initialises Firebase when [config] is usable on [platform] (`android` / `ios`).
  Future<void> init(FirebaseConfig config, {required String platform}) async {
    if (_started) return;
    if (!config.isUsableOn(platform)) {
      debugPrint('[push] Firebase is not configured for $platform in Odoo: push notifications are off.');
      return;
    }
    _started = true;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: FirebaseOptions(
            apiKey: config.apiKey,
            appId: config.appIdFor(platform),
            messagingSenderId: config.senderId,
            projectId: config.projectId,
          ),
        );
      }
      FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
      _ready = true;
      await FirebaseMessaging.instance.requestPermission();
      FirebaseMessaging.onMessage.listen((m) => _events.add(PushEvent.fromMessage(m)));
      FirebaseMessaging.onMessageOpenedApp.listen((m) => _events.add(PushEvent.fromMessage(m, opened: true)));
      // ignore: deprecated_member_use
      FirebaseMessaging.instance.onTokenRefresh.listen((t) {
        _token = t;
        unawaited(registerToken(platform));
      });
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) _events.add(PushEvent.fromMessage(initial, opened: true));
      await registerToken(platform);
    } catch (e) {
      _ready = false;
      debugPrint('[push] Push notifications are not available: $e');
    }
  }

  /// Sends the device token to Odoo (`POST /auth/push-token`).
  Future<void> registerToken(String platform) async {
    if (!_ready) return;
    try {
      // The classic FCM registration token is what an HTTP v1 sender needs (the new Installation-ID API is not used).
      // ignore: deprecated_member_use
      _token ??= await FirebaseMessaging.instance.getToken().timeout(const Duration(seconds: 10));
      final t = _token;
      if (t == null || t.isEmpty) return;
      await _api.registerPushToken(t, platform);
    } on ApiException catch (e) {
      debugPrint('[push] Could not register the push token: $e');
    } catch (e) {
      debugPrint('[push] Could not read the push token: $e');
    }
  }

  void dispose() => _events.close();
}

/// Runs in its own isolate when a push arrives while the app is in the background or closed. The system notification is
/// shown by the OS; this handler also runs one sync (outbox + pull) so the data is fresh when the technician opens the app.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  debugPrint('[push] background message ${message.data}');
  try {
    await BackgroundSync.runOnce();
  } catch (e) {
    debugPrint('[push] background sync failed: $e');
  }
}
