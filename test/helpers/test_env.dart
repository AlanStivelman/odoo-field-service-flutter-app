import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:taqnix_fsm_app/core/api/api_client.dart';
import 'package:taqnix_fsm_app/core/db/app_database.dart';
import 'package:taqnix_fsm_app/core/db/key_value_store.dart';
import 'package:taqnix_fsm_app/features/materials/data/catalog_repository.dart';
import 'package:taqnix_fsm_app/features/orders/data/order_repository.dart';
import 'package:taqnix_fsm_app/features/sync/data/outbox_repository.dart';
import 'package:taqnix_fsm_app/features/sync/data/sync_engine.dart';
import 'package:taqnix_fsm_app/features/tracking/data/tracking_repository.dart';
import 'package:taqnix_fsm_app/features/tracking/data/tracking_uploader.dart';

import 'fake_http.dart';

/// Everything a data-layer test needs: in-memory database, repositories, fake HTTP and an engine.
class TestEnv {
  TestEnv({DateTime Function()? clock, bool online = true, AppDatabase? database}) {
    this.clock = clock ?? () => DateTime.utc(2026, 10, 26, 9, 0, 0);
    db = database ?? AppDatabase(NativeDatabase.memory());
    outbox = OutboxRepository(db, clock: this.clock);
    orders = OrderRepository(db, outbox, clock: this.clock);
    catalog = CatalogRepository(db);
    kv = KeyValueStore(db);
    tracking = TrackingRepository(db);
    http = FakeAdapter();
    final dio = Dio()..httpClientAdapter = http;
    api = ApiClient(ApiSettings.fixed('http://server.test', token: 'tok'), dio: dio);
    this.online = online; // ignore: prefer_initializing_formals
    engine = SyncEngine(
      api: api,
      db: db,
      outbox: outbox,
      orders: orders,
      catalog: catalog,
      kv: kv,
      deviceId: () => 'device-1',
      isOnline: () => this.online,
      clock: this.clock,
      location: () async => (lat: 25.2, lng: 55.27),
    );
    uploader = TrackingUploader(api: api, repo: tracking, kv: kv);
  }

  /// A TestEnv on an existing database (widget tests).
  factory TestEnv.on(AppDatabase db, {DateTime Function()? clock}) => TestEnv(database: db, clock: clock ?? DateTime.now);

  late final DateTime Function() clock;
  late final AppDatabase db;
  late final OutboxRepository outbox;
  late final OrderRepository orders;
  late final CatalogRepository catalog;
  late final KeyValueStore kv;
  late final TrackingRepository tracking;
  late final FakeAdapter http;
  late final ApiClient api;
  late final SyncEngine engine;
  late final TrackingUploader uploader;
  late bool online;

  Future<void> dispose() async {
    engine.dispose();
    await db.close();
  }

  /// A minimal order JSON as the server sends it.
  static Map<String, dynamic> orderJson(int id, {String state = 'assigned', Map<String, dynamic>? extra}) => {
        'id': id,
        'name': 'FS/$id',
        'state': state,
        'priority': 0,
        'service_type': {'id': 1, 'name': 'Repair', 'color': '#2563eb'},
        'customer': {'id': 7, 'name': 'Ahmed Trading', 'phone': '+971 4 000 0000', 'email': 'a@b.com'},
        'address': {'text': '12 Garden St, Dubai'},
        'latitude': 25.2048,
        'longitude': 55.2708,
        'scheduled_start': '2026-10-26T09:00:00Z',
        'scheduled_end': '2026-10-26T10:30:00Z',
        'planned_minutes': 90,
        'timer': {'running': false, 'worked_seconds': 0, 'running_since': null},
        'materials': <Map<String, dynamic>>[],
        'photos': <Map<String, dynamic>>[],
        'checklist': <Map<String, dynamic>>[],
        'events': <Map<String, dynamic>>[],
        'time_logs': <Map<String, dynamic>>[],
        'signature': null,
        'required': {'signature': false, 'photos_before': false, 'photos_after': false, 'checklist': false},
        'updated_at': '2026-10-26T08:00:00Z',
        ...?extra,
      };

  static Map<String, dynamic> syncAnswer({
    List<Map<String, dynamic>> results = const [],
    List<Map<String, dynamic>> orders = const [],
    List<Map<String, dynamic>> offers = const [],
    List<int> removed = const [],
    String cursor = '2026-10-26T09:00:05Z',
    Map<String, dynamic>? catalog,
    List<Map<String, dynamic>>? vanStock,
  }) =>
      {
        'server_time': cursor,
        'cursor': cursor,
        'results': results,
        'orders': orders,
        'removed_order_ids': removed,
        'offers': offers,
        'catalog': ?catalog,
        'van_stock': vanStock ?? <Map<String, dynamic>>[],
      };

  static Map<String, dynamic> fixture() => jsonDecode(File('test/fixtures/sync_response.json').readAsStringSync()) as Map<String, dynamic>;
}
