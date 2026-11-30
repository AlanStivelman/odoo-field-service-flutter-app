import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/db/app_database.dart';
import 'core/providers.dart';
import 'core/services/background_sync.dart';
import 'features/session/data/session_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kDebugMode) debugPrint('Uncaught Flutter error: ${details.exceptionAsString()}');
  };

  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();
  final session = SessionStore(prefs, SecureTokenStorage());
  await session.load();
  final db = AppDatabase.open();
  unawaited(BackgroundSync.initialize());

  runApp(ProviderScope(
    // Failing providers are not retried automatically: errors show up and the user retries.
    retry: (_, _) => null,
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      sessionStoreProvider.overrideWithValue(session),
      databaseProvider.overrideWithValue(db),
    ],
    child: const FieldServiceApp(),
  ));
}
