import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/realtime/realtime_providers.dart';
import '../../../../core/realtime/realtime_service.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/destructive_action_button.dart';
import '../../../../core/widgets/feedback_state.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../../../../core/widgets/section_header.dart';
import '../providers/alerts_notifier.dart';
import '../providers/security_actions_notifier.dart';
import '../providers/security_view_providers.dart';
import '../widgets/activity_log_tile.dart';
import '../widgets/alert_details_sheet.dart';
import '../widgets/security_status_card.dart';
import '../widgets/simulation_tools_card.dart';

/// Centre de sécurité : état global, verrouillage d'urgence, journal
/// d'activité en temps réel et outils de simulation.
class SurveillanceScreen extends ConsumerWidget {
  const SurveillanceScreen({super.key});

  /// Dernières entrées affichées ; la liste complète est dans « Alertes ».
  static const int maxVisibleEntries = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(alertsNotifierProvider);
    final summary = ref.watch(securitySummaryProvider);
    final runningAction = ref.watch(securityActionsProvider);
    final actions = ref.read(securityActionsProvider.notifier);
    final alertsNotifier = ref.read(alertsNotifierProvider.notifier);

    Future<void> confirmLockdown() async {
      final confirmed = await showConfirmDialog(
        context,
        title: 'Verrouillage d\'urgence',
        message:
            'Toutes les serrures et la porte de garage seront verrouillées '
            'immédiatement et l\'alarme sera déclenchée.',
        confirmLabel: 'Verrouiller',
        destructive: true,
      );
      if (confirmed) await actions.triggerEmergencyLockdown();
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SafeHomeHeader(subtitle: 'Sécurité & Surveillance'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: alertsNotifier.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  children: [
                    if (summary != null) SecurityStatusCard(summary: summary),
                    const SizedBox(height: 24),
                    DestructiveActionButton(
                      label: 'Verrouillage d\'urgence',
                      icon: Icons.gpp_maybe_outlined,
                      isLoading: runningAction is EmergencyLockdownAction,
                      onPressed: runningAction == null ? confirmLockdown : null,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Verrouille immédiatement toutes les serrures et le garage en 1 tap',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 28),
                    SectionHeader(
                      title: 'Journal d\'activité en temps réel',
                      icon: Icons.history,
                      trailing: _LiveDot(
                        status: ref.watch(realtimeStatusProvider),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AsyncValueView(
                      value: alerts,
                      onRetry: alertsNotifier.refresh,
                      errorTitle: 'Journal indisponible',
                      data: (list) => list.isEmpty
                          ? const FeedbackState.empty(
                              icon: Icons.verified_user_outlined,
                              title: 'Aucune activité',
                              message:
                                  'Aucun événement de sécurité enregistré.',
                            )
                          : Column(
                              children: [
                                for (final alert in list.take(
                                  maxVisibleEntries,
                                )) ...[
                                  ActivityLogTile(
                                    alert: alert,
                                    onTap: () =>
                                        showAlertDetailsSheet(context, alert),
                                    onResolve: () =>
                                        alertsNotifier.resolve(alert),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () =>
                                        context.go(AppRoutes.alerts),
                                    icon: const Icon(Icons.list_alt),
                                    label: Text(
                                      'Gérer toutes les alertes (${list.length})',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 16),
                    SimulationToolsCard(
                      enabled: runningAction == null,
                      running: switch (runningAction) {
                        SimulationAction(:final incident) => incident,
                        _ => null,
                      },
                      onSimulate: actions.simulateIncident,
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

/// Pastille de la connexion temps réel au broker MQTT.
class _LiveDot extends StatelessWidget {
  const _LiveDot({required this.status});

  final RealtimeStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, message) = switch (status) {
      RealtimeStatus.connected => (AppColors.success, 'Temps réel connecté'),
      RealtimeStatus.connecting => (AppColors.warning, 'Connexion temps réel…'),
      RealtimeStatus.offline => (
        AppColors.outline,
        'Temps réel indisponible : actualisation périodique',
      ),
    };
    return Tooltip(
      message: message,
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
