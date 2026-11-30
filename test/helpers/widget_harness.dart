import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taqnix_fsm_app/core/constants/app_config.dart';
import 'package:taqnix_fsm_app/core/db/app_database.dart';
import 'package:taqnix_fsm_app/core/l10n/l10n.dart';
import 'package:taqnix_fsm_app/core/providers.dart';
import 'package:taqnix_fsm_app/core/router/app_router.dart';
import 'package:taqnix_fsm_app/core/service_providers.dart';
import 'package:taqnix_fsm_app/core/services/attachment_store.dart';
import 'package:taqnix_fsm_app/core/services/image_picker_service.dart';
import 'package:taqnix_fsm_app/core/services/location_service.dart';
import 'package:taqnix_fsm_app/core/theme/app_theme.dart';
import 'package:taqnix_fsm_app/features/session/data/session_store.dart';
import 'package:taqnix_fsm_app/features/tracking/domain/tracking_policy.dart';

import 'test_env.dart';

class MemoryTokenStorage implements TokenStorage {
  String? token;
  @override
  Future<void> delete() async => token = null;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String t) async => token = t;
}

/// A GPS that never moves.
class FakeLocation implements LocationSource {
  FakeLocation({this.fix, this.accessValue = LocationAccess.whileInUse});
  Fix? fix;
  LocationAccess accessValue;
  @override
  Future<LocationAccess> access() async => accessValue;
  @override
  Future<Fix?> currentFix({Duration timeout = AppConfig.gpsFixTimeout}) async => fix;
  @override
  Fix? get lastFix => fix;
  @override
  Future<void> openSettings() async {}
  @override
  Stream<Fix> positionStream(LocationStreamConfig config) => const Stream.empty();
  @override
  Future<LocationAccess> requestAlways() async => accessValue;
  @override
  Future<LocationAccess> requestWhenInUse() async => accessValue;
}

class FakePicker implements ImagePickerService {
  Uint8List? bytes;
  @override
  Future<Uint8List?> pick(PickSource source) async => bytes;
}

const sampleUser = {'id': 6, 'name': 'Sara Haddad', 'email': 'sara@fieldco.example', 'employee_id': 2, 'team_ids': [1], 'image_url': ''};

Map<String, dynamic> sampleConfig({Map<String, dynamic>? features, Map<String, dynamic>? tracking, Map<String, dynamic>? geofence}) => {
      'company': {
        'name': 'Fieldco',
        'currency': {'symbol': '\$', 'position': 'before', 'decimals': 2, 'code': 'USD'}
      },
      'features': {
        'signature_required': true,
        'allow_create_orders': true,
        'allow_add_products': true,
        'allow_edit_price': false,
        'show_prices': true,
        'invoice': {'create': true, 'post': true, 'send': true},
        'allow_decline': true,
        'allow_release': true,
        'allow_negative_van_stock': true,
        ...?features,
      },
      'hold_reasons': [
        {'id': 1, 'name': 'Waiting for parts', 'code': 'parts', 'requires_note': false, 'pauses_timer': true},
        {'id': 3, 'name': 'No access to the site', 'code': 'no_access', 'requires_note': true, 'pauses_timer': true},
      ],
      'service_types': [
        {'id': 1, 'name': 'Repair', 'color': '#2563eb', 'default_minutes': 90, 'billing_mode': 'time', 'checklist': []},
      ],
      'tracking': {'mode': 'off', ...?tracking},
      'geofence': {'enabled': false, ...?geofence},
      'sync': {'poll_interval_s': 120, 'photo_max_px': 800, 'photo_quality': 60},
      'map': {'tile_url': 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', 'attribution': '© OpenStreetMap contributors'},
      'firebase': {'api_key': '', 'project_id': '', 'android_app_id': '', 'ios_app_id': '', 'sender_id': ''},
    };

/// A running app on an in-memory database, signed in as a technician.
class Harness {
  Harness._(this.db, this.overrides, this.dir);

  final AppDatabase db;
  final List<dynamic> overrides;
  final Directory dir;
  late final TestEnvRepos repos = TestEnvRepos(db);

  static Future<Harness> create({
    String language = 'en',
    Map<String, dynamic>? config,
    Fix? fix,
    FakePicker? picker,
    LocationAccess access = LocationAccess.whileInUse,
  }) async {
    await initializeDateFormatting();
    SharedPreferences.setMockInitialValues({
      'session_user': jsonEncode(sampleUser),
      'session_user_id': 6,
      'session_config': jsonEncode(config ?? sampleConfig()),
      'language': language,
      'location_rationale_shown': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final tokens = MemoryTokenStorage()..token = 'tok';
    final store = SessionStore(prefs, tokens);
    await store.load();
    final db = AppDatabase(NativeDatabase.memory());
    final dir = Directory.systemTemp.createTempSync('fsm_widget');
    final overrides = [
      sharedPreferencesProvider.overrideWithValue(prefs),
      sessionStoreProvider.overrideWithValue(store),
      databaseProvider.overrideWithValue(db),
      locationSourceProvider.overrideWithValue(FakeLocation(fix: fix ?? Fix(lat: 25.19, lng: 55.265, accuracy: 10, time: DateTime.now().toUtc()), accessValue: access)),
      attachmentStoreProvider.overrideWithValue(AttachmentStore(rootProvider: () async => dir)),
      imagePickerServiceProvider.overrideWithValue(picker ?? FakePicker()),
    ];
    return Harness._(db, overrides, dir);
  }

  Widget app() => ProviderScope(
        retry: (_, _) => null,
        overrides: [for (final o in overrides) o as dynamic],
        child: const _TestApp(),
      );

  /// One screen without the router (for screens that need constructor flags).
  Widget appWith(Widget home) => ProviderScope(
        retry: (_, _) => null,
        overrides: [for (final o in overrides) o as dynamic],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            home: home,
            theme: AppTheme.light(),
            locale: Locale(ref.watch(sessionStoreProvider).language),
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          ),
        ),
      );

  ProviderContainer container(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

  Future<void> goTo(WidgetTester tester, String location) async {
    container(tester).read(routerProvider).go(location);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    // Let Riverpod and Drift cancel their streams (they use timers).
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    // The in-memory database is dropped with the test; closing it here would wait for fake-async timers.
  }
}

/// Shortcut access to the repositories on the harness database.
class TestEnvRepos {
  TestEnvRepos(AppDatabase db) : env = TestEnv.on(db);
  final TestEnv env;
}

class _TestApp extends ConsumerWidget {
  const _TestApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      theme: AppTheme.light(),
      locale: Locale(ref.watch(sessionStoreProvider).language),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
    );
  }
}
