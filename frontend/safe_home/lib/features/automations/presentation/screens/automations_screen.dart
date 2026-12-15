import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/feedback_state.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../surveillance/presentation/widgets/alert_bell_button.dart';
import '../../domain/entities/preset_scenario.dart';
import '../../domain/entities/routine.dart';
import '../providers/routines_notifier.dart';
import '../providers/scenario_runner_notifier.dart';
import '../widgets/automation_status_card.dart';
import '../widgets/quick_scenario_card.dart';
import '../widgets/routine_creator_sheet.dart';
import '../widgets/routine_rule_card.dart';

/// Scénarios « 1 clic » et règles d'automatisation.
class AutomationsScreen extends ConsumerStatefulWidget {
  const AutomationsScreen({super.key, this.newRoutineDeviceId});

  /// Ouvre directement le créateur de routine sur cet équipement
  /// (ex. depuis « Programmer une plage horaire » du thermostat).
  final int? newRoutineDeviceId;

  @override
  ConsumerState<AutomationsScreen> createState() => _AutomationsScreenState();
}

class _AutomationsScreenState extends ConsumerState<AutomationsScreen> {
  @override
  void initState() {
    super.initState();
    _openCreatorIfRequested();
  }

  @override
  void didUpdateWidget(AutomationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.newRoutineDeviceId != oldWidget.newRoutineDeviceId) {
      _openCreatorIfRequested();
    }
  }

  /// Ouvre le créateur demandé par l'URL, après avoir nettoyé celle-ci
  /// pour qu'une nouvelle demande sur le même équipement soit détectée.
  void _openCreatorIfRequested() {
    final deviceId = widget.newRoutineDeviceId;
    if (deviceId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.go(AppRoutes.automations);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showRoutineCreatorSheet(context, initialDeviceId: deviceId);
        }
      });
    });
  }

  Future<bool> _confirmDelete(Routine routine) => showConfirmDialog(
    context,
    title: 'Supprimer la routine',
    message: '« ${routine.name} » sera définitivement supprimée.',
    confirmLabel: 'Supprimer',
    destructive: true,
  );

  @override
  Widget build(BuildContext context) {
    final routines = ref.watch(routinesNotifierProvider);
    final running = ref.watch(scenarioRunnerProvider);
    final routinesNotifier = ref.read(routinesNotifierProvider.notifier);
    final activeCount =
        routines.valueOrNull?.where((routine) => routine.isActive).length ?? 0;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showRoutineCreatorSheet(context),
        backgroundColor: AppColors.primaryContainer,
        foregroundColor: AppColors.onPrimary,
        shape: const StadiumBorder(),
        icon: const Icon(Icons.add),
        label: Text(
          'Nouvelle routine',
          style: AppTextStyles.headlineMd.copyWith(color: AppColors.onPrimary),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SafeHomeHeader(actions: [AlertBellButton()]),
            Expanded(
              child: RefreshIndicator(
                onRefresh: routinesNotifier.refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 24, bottom: 120),
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: _PageTitle(),
                    ),
                    const SizedBox(height: 28),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: SectionHeader(
                        title: 'Scénarios Rapides',
                        icon: Icons.bolt_outlined,
                        trailing: _TrailingCaption('1-Clic direct'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 300,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: PresetScenario.values.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 16),
                        itemBuilder: (context, index) {
                          final scenario = PresetScenario.values[index];
                          return SizedBox(
                            width: 300,
                            child: QuickScenarioCard(
                              scenario: scenario,
                              isRunning: running == scenario,
                              onActivate: running == null
                                  ? () => ref
                                        .read(scenarioRunnerProvider.notifier)
                                        .run(scenario)
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SectionHeader(
                            title: 'Règles actives ($activeCount)',
                            icon: Icons.autorenew,
                            trailing: const _TrailingCaption('Automatique'),
                          ),
                          const SizedBox(height: 14),
                          AsyncValueView(
                            value: routines,
                            onRetry: routinesNotifier.refresh,
                            errorTitle: 'Routines indisponibles',
                            data: (list) => list.isEmpty
                                ? const FeedbackState.empty(
                                    icon: Icons.auto_mode,
                                    title: 'Aucune routine',
                                    message:
                                        'Créez votre première automatisation '
                                        'avec « Nouvelle routine ».',
                                  )
                                : _RoutineList(
                                    routines: list,
                                    onToggle: routinesNotifier.toggle,
                                    confirmDelete: _confirmDelete,
                                    onDelete: routinesNotifier.delete,
                                  ),
                          ),
                          if (routines.valueOrNull case final list?
                              when list.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            AutomationStatusCard(
                              activeCount: activeCount,
                              totalCount: list.length,
                            ),
                          ],
                        ],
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

class _RoutineList extends StatelessWidget {
  const _RoutineList({
    required this.routines,
    required this.onToggle,
    required this.confirmDelete,
    required this.onDelete,
  });

  final List<Routine> routines;
  final ValueChanged<Routine> onToggle;
  final Future<bool> Function(Routine routine) confirmDelete;
  final ValueChanged<Routine> onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final routine in routines) ...[
          Dismissible(
            key: ValueKey(routine.id),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) => confirmDelete(routine),
            onDismissed: (_) => onDelete(routine),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                color: AppColors.dangerSurface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.delete_outline, color: AppColors.error),
            ),
            child: RoutineRuleCard(
              routine: routine,
              onToggle: (_) => onToggle(routine),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _PageTitle extends StatelessWidget {
  const _PageTitle();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Scénarios & Routines',
          style: AppTextStyles.headlineXlMobile.copyWith(
            fontSize: 32,
            height: 1.15,
            fontWeight: FontWeight.w800,
            color: AppColors.onBackground,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Automatisations intelligentes actives',
          style: AppTextStyles.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Glissez une règle vers la gauche pour la supprimer.',
          style: AppTextStyles.bodySm.copyWith(color: AppColors.outline),
        ),
      ],
    );
  }
}

class _TrailingCaption extends StatelessWidget {
  const _TrailingCaption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.bodyMd.copyWith(color: AppColors.primaryContainer),
    );
  }
}
