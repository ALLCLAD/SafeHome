import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/feedback_state.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../surveillance/presentation/widgets/alert_bell_button.dart';
import '../providers/dashboard_view_providers.dart';
import '../providers/devices_notifier.dart';
import '../providers/zone_filter_notifier.dart';
import '../widgets/device_grid.dart';
import '../widgets/lock_device_cards.dart';
import '../widgets/system_status_card.dart';
import '../widgets/zone_filter_bar.dart';

/// Accueil domotique : état du système, accès rapide à la porte d'entrée,
/// filtres par pièce et commandes des équipements.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(homeSummaryProvider);
    final entranceDoor = ref.watch(entranceDoorProvider);
    final devices = ref.watch(visibleActuatorsProvider);
    final zone = ref.watch(zoneFilterProvider);
    final notifier = ref.read(devicesNotifierProvider.notifier);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SafeHomeHeader(actions: [AlertBellButton()]),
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
                          if (summary != null) ...[
                            SystemStatusCard(
                              summary: summary,
                              onTap: () => context.go(AppRoutes.surveillance),
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (entranceDoor != null) ...[
                            DoorCard(
                              device: entranceDoor,
                              showLockToggle: true,
                              onCommand: (command) =>
                                  notifier.sendCommand(entranceDoor, command),
                              confirmOpen: () => showConfirmDialog(
                                context,
                                title: 'Ouvrir la porte d\'entrée ?',
                                message:
                                    'La porte du salon sera déverrouillée '
                                    'et ouverte.',
                                confirmLabel: 'Ouvrir',
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          const SizedBox(height: 16),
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
