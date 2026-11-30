import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../features/materials/data/catalog_repository.dart';
import '../../features/orders/data/order_repository.dart';
import '../../features/session/data/session_store.dart';
import '../../features/sync/data/outbox_repository.dart';
import '../../features/sync/data/sync_engine.dart';
import '../../features/tracking/data/tracking_repository.dart';
import '../../features/tracking/data/tracking_uploader.dart';
import '../api/api_client.dart';
import '../constants/app_config.dart';
import '../db/app_database.dart';
import '../db/key_value_store.dart';
import '../utils/json_utils.dart';

/// Name of the periodic task (also the BGTaskScheduler identifier on iOS, see `Info.plist`).
Future<String> backgroundTaskId() async {
  try {
    final info = await PackageInfo.fromPlatform();
    return '${info.packageName}.sync';
  } catch (_) {
    return 'com.example.fieldservice.sync';
  }
}

/// Entry point of the background isolate started by Workmanager.
@pragma('vm:entry-point')
void backgroundCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      return await BackgroundSync.runOnce();
    } catch (e) {
      debugPrint('[background] task failed: $e');
      return false;
    }
  });
}

/// Periodic, network-constrained background task: pushes the outbox, pulls changes and flushes tracking points while
/// the app is not open. The OS decides the exact timing (every 15 minutes at best).
class BackgroundSync {
  const BackgroundSync._();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized || kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
    try {
      await Workmanager().initialize(backgroundCallbackDispatcher);
      _initialized = true;
    } catch (e) {
      debugPrint('[background] Workmanager is not available: $e');
    }
  }

  /// Registers the periodic task (safe to call at every start).
  static Future<void> schedule() async {
    if (!_initialized) return;
    try {
      final id = await backgroundTaskId();
      await Workmanager().registerPeriodicTask(
        id,
        id,
        frequency: AppConfig.backgroundSyncInterval,
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
      );
    } catch (e) {
      debugPrint('[background] Could not schedule the task: $e');
    }
  }

  static Future<void> cancel() async {
    if (!_initialized) return;
    try {
      await Workmanager().cancelAll();
    } catch (_) {}
  }

  /// One background run. Builds its own database connection, API client and engine (no UI, no Riverpod).
  static Future<bool> runOnce() async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final store = SessionStore(prefs, SecureTokenStorage());
    await store.load();
    if (store.token == null) return true; // signed out: nothing to do

    final db = AppDatabase.open();
    try {
      final kv = KeyValueStore(db);
      final outbox = OutboxRepository(db);
      final api = ApiClient(ApiSettings(
        serverUrl: () => store.serverUrl,
        token: () => store.token,
        languageCode: () => store.language.isEmpty ? 'en' : store.language,
      ));
      final engine = SyncEngine(
        api: api,
        db: db,
        outbox: outbox,
        orders: OrderRepository(db, outbox),
        catalog: CatalogRepository(db),
        kv: kv,
        deviceId: () => prefs.getString('device_id') ?? '',
        location: () async {
          final raw = await kv.get(KvKeys.lastPosition);
          if (raw == null) return null;
          final parts = raw.split(',');
          if (parts.length < 2) return null;
          final lat = double.tryParse(parts[0]);
          final lng = double.tryParse(parts[1]);
          return lat == null || lng == null ? null : (lat: lat, lng: lng);
        },
      );
      final report = await engine.run();
      final uploader = TrackingUploader(api: api, repo: TrackingRepository(db), kv: kv);
      final config = asMap(store.config)['tracking'];
      final batch = asInt(asMap(config)['batch_size'], AppConfig.defaultTrackingBatchSize);
      await uploader.flush(batchSize: batch);
      engine.dispose();
      return report.ok || report.offline;
    } finally {
      await db.close();
    }
  }
}
