import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../features/materials/data/catalog_repository.dart';
import '../features/orders/data/order_repository.dart';
import '../features/session/data/session_store.dart';
import '../features/session/providers/session_provider.dart';
import '../features/sync/data/outbox_repository.dart';
import '../features/tracking/data/tracking_repository.dart';
import 'api/api_client.dart';
import 'db/app_database.dart';
import 'db/key_value_store.dart';
import 'l10n/locale_provider.dart';
import 'services/connectivity_service.dart';

/// Overridden in `main()` (and in tests) with the real instances.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden'));
final sessionStoreProvider = Provider<SessionStore>((ref) => throw UnimplementedError('sessionStoreProvider must be overridden'));
final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('databaseProvider must be overridden'));

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  ref.onDispose(service.dispose);
  return service;
});

final keyValueStoreProvider = Provider<KeyValueStore>((ref) => KeyValueStore(ref.watch(databaseProvider)));

final outboxRepositoryProvider = Provider<OutboxRepository>((ref) => OutboxRepository(ref.watch(databaseProvider)));

final orderRepositoryProvider =
    Provider<OrderRepository>((ref) => OrderRepository(ref.watch(databaseProvider), ref.watch(outboxRepositoryProvider)));

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) => CatalogRepository(ref.watch(databaseProvider)));

final trackingRepositoryProvider = Provider<TrackingRepository>((ref) => TrackingRepository(ref.watch(databaseProvider)));

/// The HTTP client. It reads server, token and language lazily, so it never needs to be rebuilt.
final apiClientProvider = Provider<ApiClient>((ref) {
  final store = ref.watch(sessionStoreProvider);
  final connectivity = ref.watch(connectivityServiceProvider);
  return ApiClient(ApiSettings(
    serverUrl: () => store.serverUrl,
    token: () => store.token,
    languageCode: () => ref.read(languageCodeProvider),
    isOfflineSimulated: () => connectivity.simulatedOffline,
    onUnauthorized: () => ref.read(sessionProvider.notifier).expire(),
  ));
});

/// The id of this installation, sent at sign-in and with every sync.
final deviceIdProvider = Provider<String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  var id = prefs.getString('device_id');
  if (id == null) {
    id = const Uuid().v4();
    unawaited(prefs.setString('device_id', id));
  }
  return id;
});

/// Live data used all over the UI.
final outboxPendingCountProvider = StreamProvider<int>((ref) => ref.watch(outboxRepositoryProvider).watchInFlightCount());
final outboxIssueCountProvider = StreamProvider<int>((ref) => ref.watch(outboxRepositoryProvider).watchIssueCount());

final pendingOrderIdsProvider = StreamProvider<Set<int>>((ref) => ref.watch(outboxRepositoryProvider).watchPendingOrderIds());
