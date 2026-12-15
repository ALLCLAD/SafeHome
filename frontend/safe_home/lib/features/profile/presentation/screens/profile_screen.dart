import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/notifications/push_providers.dart';
import '../../../../core/realtime/realtime_providers.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/destructive_action_button.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../providers/profile_notifiers.dart';
import '../widgets/connectivity_status_card.dart';
import '../widgets/profile_identity_card.dart';
import '../widgets/profile_link_card.dart';
import '../widgets/system_telemetry_card.dart';

/// Profil utilisateur, état du système et déconnexion.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final status = ref.watch(systemStatusProvider);
    final statusNotifier = ref.read(systemStatusProvider.notifier);

    Future<void> confirmLogout() async {
      final confirmed = await showConfirmDialog(
        context,
        title: 'Se déconnecter',
        message: 'Vous devrez saisir à nouveau vos identifiants.',
        confirmLabel: 'Se déconnecter',
        destructive: true,
      );
      if (!confirmed) return;
      // L'appareil ne doit plus recevoir les alertes de ce compte.
      await ref.read(pushNotificationServiceProvider).unregister();
      await ref.read(authNotifierProvider.notifier).logout();
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SafeHomeHeader(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: statusNotifier.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  children: [
                    const _ProfileTitle(),
                    const SizedBox(height: 24),
                    if (auth is Authenticated)
                      ProfileIdentityCard(user: auth.user),
                    const SizedBox(height: 28),
                    const SectionHeader(
                      title: 'État du Système & Télémesure IoT',
                    ),
                    const SizedBox(height: 14),
                    AsyncValueView(
                      value: status,
                      onRetry: statusNotifier.refresh,
                      errorTitle: 'Serveur injoignable',
                      loadingMessage: 'Mesure de la connexion…',
                      data: (data) => SystemTelemetryCard(
                        status: data,
                        isRefreshing: status.isLoading,
                        onRefresh: statusNotifier.refresh,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ConnectivityStatusCard(
                      realtime: ref.watch(realtimeStatusProvider),
                      push: ref.watch(pushStatusProvider),
                    ),
                    const SizedBox(height: 20),
                    ProfileLinkCard(
                      icon: Icons.receipt_long_outlined,
                      title: 'Journal d\'Audit complet',
                      subtitle:
                          'Historique immuable des accès et déclenchements',
                      onTap: () => context.go(AppRoutes.auditLog),
                    ),
                    const SizedBox(height: 28),
                    DestructiveActionButton(
                      label: 'Se déconnecter',
                      icon: Icons.logout,
                      filled: false,
                      onPressed: confirmLogout,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTitle extends StatelessWidget {
  const _ProfileTitle();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mon Profil & Système',
                style: AppTextStyles.headlineXlMobile.copyWith(
                  fontSize: 28,
                  color: AppColors.onBackground,
                ),
              ),
              Text(
                'Administration du réseau domotique',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const StatusBadge(label: 'Actif', tone: StatusTone.info),
      ],
    );
  }
}
