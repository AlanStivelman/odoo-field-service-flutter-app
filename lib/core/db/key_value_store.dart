
import 'app_database.dart';

/// Keys used in the `key_values` table.
class KvKeys {
  const KvKeys._();
  static const cursor = 'sync.cursor';
  static const catalogCursor = 'sync.catalog_cursor';
  static const lastCatalogSync = 'sync.last_catalog_at';
  static const lastSyncAt = 'sync.last_at';
  static const lastSyncError = 'sync.last_error';
  static const lastServerTime = 'sync.server_time';
  static const lastPosition = 'location.last';
  static const deviceId = 'device.id';
  static const pushToken = 'push.token';
  static const trackingLastSend = 'tracking.last_send';
  static const trackingLastError = 'tracking.last_error';
  static const offlineSimulated = 'debug.offline';
}

/// Small string key/value store backed by Drift (sync cursors and bookkeeping).
class KeyValueStore {
  KeyValueStore(this._db);

  final AppDatabase _db;

  Future<String?> get(String key) async {
    final row = await (_db.select(_db.keyValues)..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> set(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.keyValues)..where((t) => t.key.equals(key))).go();
      return;
    }
    await _db.into(_db.keyValues).insertOnConflictUpdate(KeyValuesCompanion.insert(key: key, value: value));
  }

  Stream<String?> watch(String key) =>
      (_db.select(_db.keyValues)..where((t) => t.key.equals(key))).watchSingleOrNull().map((r) => r?.value);

  Future<void> removeAll(Iterable<String> keys) => (_db.delete(_db.keyValues)..where((t) => t.key.isIn(keys))).go();
}
