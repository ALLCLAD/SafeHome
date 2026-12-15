import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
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
import '../widgets/security_status_card.dart';
import '../widgets/simulation_tools_card.dart';

/// Centre de sécurité : état global, verrouillage d'urgence, journal
/// d'activité en temps réel et outils de simulation.
class SurveillanceScreen extends ConsumerWidget {
  const SurveillanceScreen({super.key});

  static const int maxVisibleEntries = 20;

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
            'Toutes les serrures, volets et la porte de garage seront fermés '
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
                      'Ferme immédiatement toutes les serrures, volets et garage en 1 tap',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 28),
                    const SectionHeader(
                      title: 'Journal d\'activité en temps réel',
                      icon: Icons.history,
                      trailing: _LiveDot(),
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
                                    onResolve: () =>
                                        alertsNotifier.resolve(alert),
                                  ),
                                  const SizedBox(height: 12),
                                ],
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

/// Point bleu signalant la mise à jour automatique du journal.
class _LiveDot extends StatelessWidget {
  const _LiveDot();

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Mise à jour automatique',
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: AppColors.primaryContainer,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
