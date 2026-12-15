import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../domain/entities/home_summary.dart';

/// Carte d'état global : connectivité des équipements.
class SystemStatusCard extends StatelessWidget {
  const SystemStatusCard({super.key, required this.summary, this.onTap});

  final HomeSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final healthy = summary.allOnline;
    final accent = healthy ? AppColors.success : AppColors.warning;
    final count = '(${summary.onlineDevices}/${summary.totalDevices})';

    return SafeCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: healthy
                  ? AppColors.successSurface
                  : AppColors.warningSurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              healthy ? Icons.check_circle_outline : Icons.wifi_off_rounded,
              color: healthy
                  ? AppColors.onSuccessSurface
                  : AppColors.onWarningSurface,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        healthy ? 'Système normal' : 'Équipements hors ligne',
                        style: AppTextStyles.labelLg.copyWith(
                          color: AppColors.onBackground,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  healthy
                      ? 'Tous les appareils connectés $count'
                      : 'Appareils connectés $count',
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
        ],
      ),
    );
  }
}
