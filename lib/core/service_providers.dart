import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/materials/data/materials_service.dart';
import '../features/orders/data/job_actions.dart';
import '../features/settings/data/data_management.dart';
import '../features/orders/models/order.dart';
import '../features/orders/models/order_state.dart';
import '../features/session/models/remote_config.dart';
import '../features/session/providers/session_provider.dart';
import '../features/sync/data/sync_controller.dart';
import '../features/sync/models/outbox_op.dart';
import '../features/sync/data/sync_engine.dart';
import '../features/tracking/data/tracking_service.dart';
import '../features/tracking/data/tracking_uploader.dart';
import '../l10n/app_localizations.dart';
import 'db/key_value_store.dart';
import 'l10n/locale_provider.dart';
import 'providers.dart';
import 'services/attachment_store.dart';
import 'services/document_service.dart';
import 'services/image_picker_service.dart';
import 'services/location_service.dart';
import 'services/notification_service.dart';
import 'services/push_service.dart';

/// Strings for code that runs outside the widget tree (notifications).
final appStringsProvider = Provider<AppLocalizations>((ref) => lookupAppLocalizations(ref.watch(localeProvider)));

final locationSourceProvider = Provider<LocationSource>((ref) => GeolocatorLocationSource());

final imagePickerServiceProvider = Provider<ImagePickerService>((ref) => PluginImagePickerService());

final documentServiceProvider = Provider<DocumentService>((ref) => DocumentService(ref.watch(apiClientProvider)));

final attachmentStoreProvider = Provider<AttachmentStore>((ref) => AttachmentStore());

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  ref.onDispose(service.dispose);
  return service;
});

// ---------------------------------------------------------------- sync

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final connectivity = ref.watch(connectivityServiceProvider);
  final kv = ref.watch(keyValueStoreProvider);
  final location = ref.watch(locationSourceProvider);
  final engine = SyncEngine(
    api: ref.watch(apiClientProvider),
    db: ref.watch(databaseProvider),
    outbox: ref.watch(outboxRepositoryProvider),
    orders: ref.watch(orderRepositoryProvider),
    catalog: ref.watch(catalogRepositoryProvider),
    kv: kv,
    deviceId: () => ref.read(deviceIdProvider),
    isOnline: () => connectivity.isOnline,
    location: () async {
      final fix = location.lastFix;
      if (fix != null) return (lat: fix.lat, lng: fix.lng);
      final raw = await kv.get(KvKeys.lastPosition);
      final parts = raw?.split(',');
      if (parts == null || parts.length < 2) return null;
      final lat = double.tryParse(parts[0]);
      final lng = double.tryParse(parts[1]);
      return lat == null || lng == null ? null : (lat: lat, lng: lng);
    },
  );
  ref.onDispose(engine.dispose);
  return engine;
});

final syncControllerProvider = Provider<SyncController>((ref) {
  final controller = SyncController(
    engine: ref.watch(syncEngineProvider),
    afterSync: (report) async {
      if (report.ok) await ref.read(sessionProvider.notifier).refreshConfig();
    },
  );
  ref.onDispose(controller.dispose);
  return controller;
});

/// Live sync status for the app bar chip.
final syncStatusProvider = StreamProvider<SyncStatus>((ref) async* {
  final engine = ref.watch(syncEngineProvider);
  await engine.restoreStatus();
  yield engine.status;
  yield* engine.statusStream;
});

/// One-off messages from the sync engine (shown as snackbars).
final syncNoticeProvider = StreamProvider<SyncNotice>((ref) => ref.watch(syncEngineProvider).notices);

/// True when requests can work (network present and not simulated offline).
final onlineProvider = StreamProvider<bool>((ref) async* {
  final c = ref.watch(connectivityServiceProvider);
  yield c.isOnline;
  yield* c.onlineChanges;
});

// ---------------------------------------------------------------- actions

final jobActionsProvider = Provider<JobActions>((ref) {
  return JobActions(
    orders: ref.watch(orderRepositoryProvider),
    location: ref.watch(locationSourceProvider),
    attachments: ref.watch(attachmentStoreProvider),
    config: () => ref.read(configProvider),
    requestSync: () => ref.read(syncControllerProvider).requestSoon(),
  );
});

final dataManagementProvider = Provider<DataManagement>((ref) => DataManagement(
      db: ref.watch(databaseProvider),
      outbox: ref.watch(outboxRepositoryProvider),
      attachments: ref.watch(attachmentStoreProvider),
    ));

final materialsServiceProvider = Provider<MaterialsService>((ref) => MaterialsService(
      actions: ref.watch(jobActionsProvider),
      orders: ref.watch(orderRepositoryProvider),
      catalog: ref.watch(catalogRepositoryProvider),
      api: ref.watch(apiClientProvider),
      connectivity: ref.watch(connectivityServiceProvider),
      config: () => ref.read(configProvider),
    ));

// ---------------------------------------------------------------- orders (live)

final myOrdersProvider = StreamProvider<List<Order>>((ref) => ref.watch(orderRepositoryProvider).watchMine());
final offersProvider = StreamProvider<List<Order>>((ref) => ref.watch(orderRepositoryProvider).watchOffers());
/// Outbox operations of one order (for the "will be sent when online" markers).
final orderOpsProvider = StreamProvider.family<List<OutboxOp>, int>((ref, id) => ref.watch(outboxRepositoryProvider).watchForOrder(id));

final orderProvider = StreamProvider.family<Order?, int>((ref, id) => ref.watch(orderRepositoryProvider).watchOrder(id));

/// Orders the technician is working on (travelling, on site, in progress, on hold).
final activeOrdersProvider = Provider<List<Order>>((ref) {
  final orders = ref.watch(myOrdersProvider).value ?? const <Order>[];
  return orders.where((o) => !o.removed && o.state.isActive).toList();
});

// ---------------------------------------------------------------- tracking and geofence

final trackingUploaderProvider = Provider<TrackingUploader>((ref) => TrackingUploader(
      api: ref.watch(apiClientProvider),
      repo: ref.watch(trackingRepositoryProvider),
      kv: ref.watch(keyValueStoreProvider),
    ));

final trackingServiceProvider = Provider<TrackingService>((ref) {
  final kv = ref.watch(keyValueStoreProvider);
  final location = ref.watch(locationSourceProvider);
  DateTime? lastSaved;
  final service = TrackingService(
    location: location,
    repo: ref.watch(trackingRepositoryProvider),
    uploader: ref.watch(trackingUploaderProvider),
    connectivity: ref.watch(connectivityServiceProvider),
    notificationTitle: () => ref.read(appStringsProvider).trackingNotificationTitle,
    notificationText: () => ref.read(appStringsProvider).trackingNotificationText,
    onFix: (fix) {
      // Keep the last position for the background sync task (offers need a location).
      final now = DateTime.now();
      if (lastSaved == null || now.difference(lastSaved!) > const Duration(seconds: 30)) {
        lastSaved = now;
        unawaited(kv.set(KvKeys.lastPosition, '${fix.lat},${fix.lng}'));
      }
    },
  );
  ref.onDispose(() => unawaited(service.dispose()));

  void apply() {
    final session = ref.read(sessionProvider);
    final config = session.config;
    unawaited(service.update(
      signedIn: session.isSignedIn,
      tracking: config.tracking,
      geofence: config.geofence,
      activeOrders: ref.read(activeOrdersProvider),
    ));
  }

  ref.listen(activeOrdersProvider, (_, _) => apply());
  ref.listen(sessionProvider, (_, _) => apply());
  apply();
  return service;
});

final trackingStateProvider = StreamProvider<TrackingState>((ref) async* {
  final service = ref.watch(trackingServiceProvider);
  yield service.state;
  yield* service.states;
});

final trackingQueueSizeProvider = StreamProvider<int>((ref) => ref.watch(trackingRepositoryProvider).watchCount());

/// Arrival prompts waiting to be shown as a dialog (order ids).
class ArrivalPromptNotifier extends Notifier<List<int>> {
  @override
  List<int> build() => const [];

  void add(int orderId) {
    if (!state.contains(orderId)) state = [...state, orderId];
  }

  void remove(int orderId) => state = state.where((e) => e != orderId).toList();
}

final arrivalPromptProvider = NotifierProvider<ArrivalPromptNotifier, List<int>>(ArrivalPromptNotifier.new);

/// Reacts to arrivals (device geofence, tracking-batch hint, `geofence_arrival` push) according to `geofence.action`.
class ArrivalCoordinator {
  ArrivalCoordinator(this.ref);

  final Ref ref;
  final Set<int> _handled = {};

  Future<void> handle(ArrivalEvent event) async {
    final orders = ref.read(orderRepositoryProvider);
    final order = await orders.getOrder(event.orderId);
    if (order == null) return;
    if (order.state != OrderState.enRoute) {
      _handled.remove(order.id);
      return;
    }
    if (!_handled.add(order.id)) return; // one reaction per arrival
    final action = event.action ?? ref.read(configProvider).geofence.action;
    final actions = ref.read(jobActionsProvider);
    switch (action) {
      case GeofenceAction.prompt:
        final s = ref.read(appStringsProvider);
        await ref.read(notificationServiceProvider).show(
              id: NotificationService.arrivalId(order.id),
              title: s.arrivalNotificationTitle,
              body: s.arrivalNotificationBody(order.name),
              payload: 'order:${order.id}',
              channel: NotificationService.channelGeofence,
            );
        ref.read(arrivalPromptProvider.notifier).add(order.id);
      case GeofenceAction.autoArrived:
        if (event.fromServer) {
          unawaited(ref.read(syncControllerProvider).syncNow());
        } else {
          await actions.moveTo(order.id, OrderState.arrived, source: 'geofence');
        }
      case GeofenceAction.autoStart:
        if (event.fromServer) {
          unawaited(ref.read(syncControllerProvider).syncNow());
        } else {
          await actions.moveTo(order.id, OrderState.arrived, source: 'geofence');
          await actions.moveTo(order.id, OrderState.inProgress, source: 'geofence');
        }
    }
  }

  /// Forget handled arrivals of orders that left the en_route state (so a new trip can prompt again).
  void prune(List<Order> orders) {
    _handled.removeWhere((id) => !orders.any((o) => o.id == id && o.state == OrderState.enRoute));
  }
}

final arrivalCoordinatorProvider = Provider<ArrivalCoordinator>((ref) {
  final coordinator = ArrivalCoordinator(ref);
  final tracking = ref.watch(trackingServiceProvider);
  final sub = tracking.arrivals.listen((e) => unawaited(coordinator.handle(e)));
  ref.onDispose(sub.cancel);
  ref.listen(myOrdersProvider, (_, next) => coordinator.prune(next.value ?? const []));
  return coordinator;
});

// ---------------------------------------------------------------- push

final pushServiceProvider = Provider<PushService>((ref) {
  final service = PushService(ref.watch(apiClientProvider));
  ref.onDispose(service.dispose);
  return service;
});

String get currentPlatformName => defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

/// Starts Firebase push from the server config once signed in, and reacts to messages.
final pushBootstrapProvider = Provider<void>((ref) {
  final push = ref.watch(pushServiceProvider);
  final notifications = ref.watch(notificationServiceProvider);
  final sub = push.events.listen((event) async {
    final strings = ref.read(appStringsProvider);
    // Every push is answered by syncing.
    unawaited(ref.read(syncControllerProvider).syncNow());
    if (event.type == 'geofence_arrival' && event.orderId != null) {
      ref.read(trackingServiceProvider).reportServerHint(event.orderId!);
      return;
    }
    if (!event.opened && (event.title != null || event.body != null)) {
      await notifications.show(
        id: event.orderId ?? 1,
        title: event.title ?? strings.appName,
        body: event.body ?? '',
        payload: event.orderId == null ? null : 'order:${event.orderId}',
      );
    }
    if (event.opened && event.orderId != null) {
      ref.read(pendingRouteProvider.notifier).set('/job/${event.orderId}');
    }
  });
  ref.onDispose(sub.cancel);

  void start() {
    final session = ref.read(sessionProvider);
    if (!session.isSignedIn) return;
    unawaited(push.init(session.config.firebase, platform: currentPlatformName));
  }

  ref.listen(sessionProvider, (_, _) => start());
  start();
});

/// A route requested from outside the widget tree (notification tap, push).
class PendingRouteNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? route) => state = route;
}

final pendingRouteProvider = NotifierProvider<PendingRouteNotifier, String?>(PendingRouteNotifier.new);

/// Opens the job when a local notification is tapped.
final notificationTapProvider = Provider<void>((ref) {
  final notifications = ref.watch(notificationServiceProvider);
  final sub = notifications.taps.listen((payload) {
    if (payload.startsWith('order:')) {
      ref.read(pendingRouteProvider.notifier).set('/job/${payload.substring(6)}');
    }
  });
  ref.onDispose(sub.cancel);
});

/// Global debug helpers.
void debugLog(String message) {
  if (kDebugMode) debugPrint(message);
}

/// Shows an app-wide message from outside widgets.
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
