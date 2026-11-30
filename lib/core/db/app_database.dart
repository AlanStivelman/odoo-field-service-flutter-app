import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../constants/app_config.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The local SQLite database (Drift). The UI reads only from here.
@DriftDatabase(tables: [
  Orders,
  OrderMaterials,
  OrderPhotos,
  OrderSignatures,
  OrderChecklist,
  OrderTimeLogs,
  OrderEvents,
  CatalogProducts,
  TrackingPoints,
  OutboxOps,
  KeyValues,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database. WAL mode lets the background sync task (another isolate) and the
  /// app share the file safely.
  factory AppDatabase.open() => AppDatabase(
        driftDatabase(
          name: AppConfig.databaseName,
          native: DriftNativeOptions(
            setup: (db) {
              db.execute('PRAGMA journal_mode=WAL');
              db.execute('PRAGMA busy_timeout=5000');
            },
          ),
        ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
        // Add `onUpgrade` steps here when schemaVersion is increased.
      );

  /// Wipes every table (sign-out / "clear local data").
  Future<void> clearAll() async {
    await transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
  }
}
