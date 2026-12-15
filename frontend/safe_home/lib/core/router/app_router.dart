import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_notifier.dart';
import '../../features/auth/presentation/providers/auth_state.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/automations/presentation/screens/automations_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/thermostat_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/audit_log_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/surveillance/presentation/screens/alert_detail_screen.dart';
import '../../features/surveillance/presentation/screens/alerts_screen.dart';
import '../../features/surveillance/presentation/screens/surveillance_screen.dart';
import '../constants/app_colors.dart';
import '../widgets/feedback_state.dart';
import 'app_routes.dart';
import 'auth_redirect.dart';
import 'main_shell.dart';

/// Routeur de l'application, réévalué à chaque changement d'état d'auth.
final appRouterProvider = Provider<GoRouter>((ref) {
  // Pont Riverpod → Listenable : le routeur n'est jamais recréé, seul
  // son `redirect` est réévalué quand l'état d'authentification change.
  final authState = ValueNotifier<AuthState>(ref.read(authNotifierProvider));
  ref.listen(authNotifierProvider, (_, next) => authState.value = next);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authState,
    redirect: (context, state) =>
        authRedirect(authState.value, state.matchedLocation),
    errorBuilder: (context, state) => Scaffold(
      body: FeedbackState.empty(
        icon: Icons.explore_off_outlined,
        title: 'Page introuvable',
        actionLabel: 'Retour à l\'accueil',
        onAction: () => context.go(AppRoutes.dashboard),
      ),
    ),
    routes: [
      // Restauration de la session : le splash natif reste affiché par-dessus
      // (voir `main.dart`), cette page n'est qu'un fond de même couleur.
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) =>
            const ColoredBox(color: AppColors.scaffoldBackground),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (context, state) => const DashboardScreen(),
                routes: [
                  GoRoute(
                    path: AppRoutes.thermostatSegment,
                    builder: (context, state) => ThermostatScreen(
                      deviceId:
                          int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.surveillance,
                builder: (context, state) => const SurveillanceScreen(),
                routes: [
                  GoRoute(
                    path: AppRoutes.alertsSegment,
                    builder: (context, state) => const AlertsScreen(),
                    routes: [
                      GoRoute(
                        path: AppRoutes.alertDetailSegment,
                        builder: (context, state) => AlertDetailScreen(
                          alertId:
                              int.tryParse(state.pathParameters['id'] ?? '') ??
                              -1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.automations,
                builder: (context, state) => AutomationsScreen(
                  newRoutineDeviceId: int.tryParse(
                    state.uri.queryParameters[AppRoutes.newRoutineParam] ?? '',
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: AppRoutes.auditSegment,
                    builder: (context, state) => const AuditLogScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authState.dispose();
  });
  return router;
});
