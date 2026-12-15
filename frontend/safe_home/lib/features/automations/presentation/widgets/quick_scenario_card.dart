import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/preset_scenario.dart';
import 'scenario_visuals.dart';

/// Carte d'un scénario « 1 clic » avec son bouton « Activer ».
class QuickScenarioCard extends StatelessWidget {
  const QuickScenarioCard({
    super.key,
    required this.scenario,
    required this.onActivate,
    this.isRunning = false,
  });

  final PresetScenario scenario;
  final VoidCallback? onActivate;
  final bool isRunning;

  @override
  Widget build(BuildContext context) {
    return SafeCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(
                icon: scenario.icon,
                color: scenario.iconColor,
                background: scenario.iconBackground,
                size: 56,
              ),
              const Spacer(),
              StatusBadge(
                label: isRunning ? 'En cours' : 'Prêt',
                tone: StatusTone.warning,
                showDot: false,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            scenario.title,
            style: AppTextStyles.headlineLg.copyWith(
              fontSize: 24,
              color: AppColors.onBackground,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              scenario.description,
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          PrimaryActionButton(
            label: 'Activer',
            icon: Icons.play_arrow_outlined,
            isLoading: isRunning,
            onPressed: onActivate,
          ),
        ],
      ),
    );
  }
}
