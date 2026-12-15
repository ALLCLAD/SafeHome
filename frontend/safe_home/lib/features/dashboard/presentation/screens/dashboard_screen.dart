import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/feedback_state.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../../auth/presentation/providers/auth_state.dart';
import '../../../surveillance/presentation/widgets/alert_bell_button.dart';
import '../providers/dashboard_view_providers.dart';
import '../providers/devices_notifier.dart';
import '../providers/zone_filter_notifier.dart';
import '../widgets/dashboard_greeting.dart';
import '../widgets/device_grid.dart';
import '../widgets/system_status_card.dart';
import '../widgets/zone_filter_bar.dart';

/// Accueil domotique : résumé, filtres par pièce et commandes des
/// équipements.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authNotifierProvider);
    final user = auth is Authenticated ? auth.user : null;
    final summary = ref.watch(homeSummaryProvider);
    final devices = ref.watch(visibleActuatorsProvider);
    final zone = ref.watch(zoneFilterProvider);
    final notifier = ref.read(devicesNotifierProvider.notifier);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SafeHomeHeader(
              actions: [
                const AlertBellButton(),
                const SizedBox(width: 4),
                _AvatarButton(
                  initials: user?.initials ?? '?',
                  onTap: () => context.go(AppRoutes.profile),
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: notifier.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DashboardGreeting(
                            firstName: user?.firstName ?? '',
                            summary: summary,
                          ),
                          if (summary != null) ...[
                            const SizedBox(height: 24),
                            SystemStatusCard(
                              summary: summary,
                              onTap: () => context.go(AppRoutes.surveillance),
                            ),
                          ],
                          const SizedBox(height: 28),
                          const SectionHeader(title: 'Pièces', uppercase: true),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                    ZoneFilterBar(
                      selected: zone,
                      onSelected: ref.read(zoneFilterProvider.notifier).select,
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: AsyncValueView(
                        value: devices,
                        onRetry: notifier.refresh,
                        errorTitle: 'Équipements indisponibles',
                        loadingMessage: 'Chargement des équipements…',
                        data: (list) => list.isEmpty
                            ? const FeedbackState.empty(
                                icon: Icons.devices_other,
                                title: 'Aucun équipement',
                                message: 'Aucun équipement dans cette pièce.',
                              )
                            : DeviceGrid(
                                devices: list,
                                onCommand: notifier.sendCommand,
                                onOpenThermostat: (device) => context.go(
                                  AppRoutes.thermostatDetail(device.id),
                                ),
                              ),
                      ),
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

class _AvatarButton extends StatelessWidget {
  const _AvatarButton({required this.initials, required this.onTap});

  final String initials;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Mon profil',
      excludeSemantics: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primaryContainer,
          child: Text(
            initials,
            style: AppTextStyles.labelLg.copyWith(
              fontSize: 17,
              color: AppColors.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
