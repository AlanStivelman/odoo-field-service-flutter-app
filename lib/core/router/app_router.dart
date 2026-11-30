import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/completion/screens/complete_screen.dart';
import '../../features/create_order/screens/create_order_screen.dart';
import '../../features/job_detail/screens/full_map_screen.dart';
import '../../features/job_detail/screens/job_screen.dart';
import '../../features/jobs/screens/jobs_screen.dart';
import '../../features/materials/screens/materials_screen.dart';
import '../../features/materials/screens/product_search_screen.dart';
import '../../features/materials/screens/scanner_screen.dart';
import '../../features/proof/screens/photos_screen.dart';
import '../../features/proof/screens/signature_screen.dart';
import '../../features/session/providers/session_provider.dart';
import '../../features/session/screens/login_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/sync/screens/sync_issues_screen.dart';
import '../../features/tracking/screens/location_permission_screen.dart';
import '../../features/tracking/screens/tracking_diagnostics_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Routes of the app. Signed-out users are redirected to `/login`.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider.select((s) => s.isSignedIn), (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  int id(GoRouterState s) => int.tryParse(s.pathParameters['id'] ?? '') ?? 0;

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final signedIn = ref.read(sessionProvider).isSignedIn;
      final atLogin = state.matchedLocation == '/login';
      if (!signedIn) return atLogin ? null : '/login';
      if (atLogin) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/', builder: (_, _) => const JobsScreen()),
      GoRoute(
        path: '/job/:id',
        builder: (_, s) => JobScreen(orderId: id(s)),
        routes: [
          GoRoute(path: 'map', builder: (_, s) => FullMapScreen(orderId: id(s))),
          GoRoute(
            path: 'materials',
            builder: (_, s) => MaterialsScreen(orderId: id(s)),
            routes: [
              GoRoute(path: 'add', builder: (_, s) => ProductSearchScreen(orderId: id(s))),
              GoRoute(path: 'scan', builder: (_, s) => ScannerScreen(orderId: id(s))),
            ],
          ),
          GoRoute(path: 'photos', builder: (_, s) => PhotosScreen(orderId: id(s))),
          GoRoute(path: 'signature', builder: (_, s) => SignatureScreen(orderId: id(s))),
          GoRoute(path: 'complete', builder: (_, s) => CompleteScreen(orderId: id(s))),
        ],
      ),
      GoRoute(path: '/create-order', builder: (_, _) => const CreateOrderScreen()),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const SettingsScreen(),
        routes: [
          GoRoute(path: 'sync-issues', builder: (_, _) => const SyncIssuesScreen()),
          GoRoute(path: 'tracking', builder: (_, _) => const TrackingDiagnosticsScreen()),
        ],
      ),
      GoRoute(path: '/location-permission', builder: (_, _) => const LocationPermissionScreen()),
    ],
  );
});
