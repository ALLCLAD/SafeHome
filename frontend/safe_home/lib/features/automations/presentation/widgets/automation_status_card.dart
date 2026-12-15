import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/safe_card.dart';

/// Synthèse du moteur d'automatisation (règles actives / total).
class AutomationStatusCard extends StatelessWidget {
  const AutomationStatusCard({
    super.key,
    required this.activeCount,
    required this.totalCount,
  });

  final int activeCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final operational = activeCount > 0;
    return SafeCard(
      color: AppColors.surfaceContainerLow,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: operational
                  ? AppColors.tertiaryContainer
                  : AppColors.outline,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              operational
                  ? Icons.check_circle_outline
                  : Icons.pause_circle_outline,
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  operational
                      ? 'Système automatisé opérationnel'
                      : 'Aucune règle active',
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.onBackground,
                  ),
                ),
                Text(
                  '$activeCount règle${activeCount > 1 ? 's' : ''} active'
                  '${activeCount > 1 ? 's' : ''} sur $totalCount',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
