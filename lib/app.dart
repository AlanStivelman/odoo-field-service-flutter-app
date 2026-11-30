import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_config.dart';
import 'core/l10n/l10n.dart';
import 'core/l10n/locale_provider.dart';
import 'core/providers.dart';
import 'core/router/app_router.dart';
import 'core/service_providers.dart';
import 'core/services/background_sync.dart';
import 'core/services/location_service.dart';
import 'core/theme/app_theme.dart';
import 'features/jobs/providers/jobs_providers.dart';
import 'features/orders/models/order_state.dart';
import 'features/session/providers/session_provider.dart';
import 'features/sync/data/sync_engine.dart';

/// Root widget: theme, language, routing and the long-lived services (sync, tracking, geofence, push).
class FieldServiceApp extends ConsumerStatefulWidget {
  const FieldServiceApp({super.key});

  @override
  ConsumerState<FieldServiceApp> createState() => _FieldServiceAppState();
}

class _FieldServiceAppState extends ConsumerState<FieldServiceApp> with WidgetsBindingObserver {
  bool _started = false;
  bool _showingArrival = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onSessionChanged(ref.read(sessionProvider).isSignedIn));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && ref.read(sessionProvider).isSignedIn) {
      ref.read(syncControllerProvider).requestSoon(delay: Duration.zero);
      ref.read(trackingServiceProvider).refreshAccess();
    }
  }

  /// Starts or stops everything that only makes sense while signed in.
  Future<void> _onSessionChanged(bool signedIn) async {
    final sync = ref.read(syncControllerProvider);
    if (signedIn && !_started) {
      _started = true;
      final config = ref.read(configProvider);
      sync.start(pollInterval: Duration(seconds: config.sync.pollIntervalSeconds));
      await ref.read(outboxRepositoryProvider).recoverInterrupted();
      unawaited(sync.syncNow(includeCatalog: true));
      unawaited(BackgroundSync.schedule());
      final notifications = ref.read(notificationServiceProvider);
      final s = ref.read(appStringsProvider);
      await notifications.init(jobsChannelName: s.channelJobs, geofenceChannelName: s.channelArrival);
      final launch = notifications.launchPayload;
      if (launch != null && launch.startsWith('order:')) ref.read(pendingRouteProvider.notifier).set('/job/${launch.substring(6)}');
      unawaited(ref.read(myPositionProvider.notifier).refresh());
      _maybeAskLocation();
    } else if (!signedIn && _started) {
      _started = false;
      sync.stop();
    }
  }

  /// First time after sign-in: explain and ask for the location permission when tracking or the geofence needs it.
  Future<void> _maybeAskLocation() async {
    final config = ref.read(configProvider);
    if (!config.tracking.enabled && !config.geofence.enabled) return;
    final prefs = ref.read(sharedPreferencesProvider);
    if (prefs.getBool('location_rationale_shown') ?? false) return;
    final access = await ref.read(locationSourceProvider).access();
    if (access != LocationAccess.notDetermined && access != LocationAccess.denied) return;
    await prefs.setBool('location_rationale_shown', true);
    if (!mounted) return;
    ref.read(routerProvider).push('/location-permission');
  }

  Future<void> _showArrival(int orderId) async {
    if (_showingArrival) return;
    final context = rootNavigatorKey.currentContext;
    if (context == null) return;
    final order = await ref.read(orderRepositoryProvider).getOrder(orderId);
    if (order == null || order.state != OrderState.enRoute || !context.mounted) {
      ref.read(arrivalPromptProvider.notifier).remove(orderId);
      return;
    }
    _showingArrival = true;
    final l10n = context.l10n;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.flag_circle, size: 44, color: Color(0xFF16A34A)),
        title: Text(l10n.arrivalDialogTitle),
        content: Text(l10n.arrivalDialogBody(order.name.isEmpty ? (order.customer?.name ?? '') : '${order.name} · ${order.customer?.name ?? ''}')),
        actionsOverflowDirection: VerticalDirection.down,
        actions: [
          SizedBox(width: double.infinity, height: 52, child: FilledButton(onPressed: () => Navigator.pop(ctx, 'start'), child: Text(l10n.startWork))),
          SizedBox(width: double.infinity, height: 52, child: FilledButton.tonal(onPressed: () => Navigator.pop(ctx, 'arrived'), child: Text(l10n.markArrived))),
          SizedBox(width: double.infinity, height: 48, child: TextButton(onPressed: () => Navigator.pop(ctx, 'later'), child: Text(l10n.later))),
        ],
      ),
    );
    _showingArrival = false;
    ref.read(arrivalPromptProvider.notifier).remove(orderId);
    final actions = ref.read(jobActionsProvider);
    try {
      if (choice == 'arrived') {
        await actions.moveTo(orderId, OrderState.arrived, source: 'geofence');
      } else if (choice == 'start') {
        await actions.moveTo(orderId, OrderState.arrived, source: 'geofence');
        await actions.moveTo(orderId, OrderState.inProgress, source: 'geofence');
      }
    } catch (_) {}
    final router = ref.read(routerProvider);
    if (choice != null && choice != 'later') {
      router.go('/');
      router.push('/job/$orderId');
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);

    // Long-lived services.
    ref.watch(trackingServiceProvider);
    ref.watch(arrivalCoordinatorProvider);
    ref.watch(pushBootstrapProvider);
    ref.watch(notificationTapProvider);

    ref.listen(sessionProvider.select((s) => s.isSignedIn), (_, signedIn) => _onSessionChanged(signedIn));
    ref.listen<AsyncValue<bool>>(onlineProvider, (prev, next) {
      if (next.value == true && prev?.value == false && ref.read(sessionProvider).isSignedIn) {
        ref.read(syncControllerProvider).onOnline();
      }
    });
    ref.listen<AsyncValue<SyncNotice>>(syncNoticeProvider, (_, next) {
      final notice = next.value;
      if (notice == null) return;
      final ctx = rootNavigatorKey.currentContext;
      if (ctx == null) return;
      final l10n = ctx.l10n;
      final text = switch (notice.kind) {
        SyncNoticeKind.alreadyTaken => l10n.noticeAlreadyTaken,
        SyncNoticeKind.orderCreated => l10n.noticeOrderCreated,
        SyncNoticeKind.orderRemoved => l10n.noticeOrderRemoved,
        SyncNoticeKind.issue => l10n.noticeSyncIssue,
      };
      scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(content: Text(text)));
    });
    ref.listen<List<int>>(arrivalPromptProvider, (_, list) {
      if (list.isNotEmpty) _showArrival(list.first);
    });
    ref.listen<String?>(pendingRouteProvider, (_, route) {
      if (route != null && ref.read(sessionProvider).isSignedIn) {
        ref.read(routerProvider).push(route);
        ref.read(pendingRouteProvider.notifier).set(null);
      }
    });

    return MaterialApp.router(
      title: AppConfig.defaultAppName,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppConfig.supportedLanguages.map(Locale.new).toList(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
