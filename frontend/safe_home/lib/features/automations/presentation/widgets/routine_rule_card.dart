import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/routine.dart';

/// Carte d'une règle active : nom, déclencheur, interrupteur et
/// résumé « QUAND → ALORS ».
class RoutineRuleCard extends StatelessWidget {
  const RoutineRuleCard({
    super.key,
    required this.routine,
    required this.onToggle,
  });

  final Routine routine;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final critical = routine.isHighPriority;
    final (triggerIcon, triggerLabel, condition) = _describeTrigger();
    final conditionColor = critical ? AppColors.error : AppColors.onBackground;

    return SafeCard(
      borderRadius: 20,
      borderColor: critical ? AppColors.danger.withValues(alpha: 0.3) : null,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      routine.name,
                      style: AppTextStyles.headlineMd.copyWith(
                        color: AppColors.onBackground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _TriggerChip(
                      icon: triggerIcon,
                      label: triggerLabel,
                      critical: critical,
                    ),
                  ],
                ),
              ),
              if (critical) ...[
                const SizedBox(width: 8),
                const StatusBadge(
                  label: 'Priorité Haute',
                  tone: StatusTone.danger,
                  showDot: false,
                ),
              ],
              const SizedBox(width: 8),
              Switch(value: routine.isActive, onChanged: onToggle),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 14),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 4,
            children: [
              Text(
                condition,
                style: AppTextStyles.labelLg.copyWith(
                  fontWeight: FontWeight.w500,
                  color: conditionColor,
                ),
              ),
              Icon(Icons.arrow_forward, size: 18, color: conditionColor),
              Text(
                routine.action.label,
                style: AppTextStyles.bodyMd.copyWith(
                  color: critical
                      ? AppColors.onBackground
                      : AppColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _period(int hour) => hour < 12
      ? 'chaque matin'
      : hour < 18
      ? 'chaque jour'
      : 'chaque soir';

  (IconData, String, String) _describeTrigger() {
    return switch (routine.trigger) {
      TimeTrigger(:final hour, :final minute) => (
        Icons.schedule,
        '${DateFormatter.compactTime(hour, minute)} ${_period(hour)}',
        'À ${DateFormatter.compactTime(hour, minute)}',
      ),
      EventTrigger(:final label) => (
        routine.isHighPriority
            ? Icons.local_fire_department_outlined
            : Icons.visibility_outlined,
        label,
        'Si ${label.split(' • ').first.toLowerCase()}',
      ),
      CustomTrigger(:final label) => (Icons.bolt_outlined, label, 'Quand'),
    };
  }
}

class _TriggerChip extends StatelessWidget {
  const _TriggerChip({
    required this.icon,
    required this.label,
    required this.critical,
  });

  final IconData icon;
  final String label;
  final bool critical;

  @override
  Widget build(BuildContext context) {
    final color = critical ? AppColors.error : AppColors.primaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: critical ? AppColors.dangerSurface : AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMd.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
