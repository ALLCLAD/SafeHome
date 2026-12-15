import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../domain/entities/alert.dart';
import 'alert_visuals.dart';

/// Ligne du journal d'activité : heure, message, pièce et action
/// « Résoudre » pour une alerte encore active. [onTap] ouvre le détail.
class ActivityLogTile extends StatelessWidget {
  const ActivityLogTile({
    super.key,
    required this.alert,
    this.onResolve,
    this.onTap,
  });

  final Alert alert;
  final VoidCallback? onResolve;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SafeCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      borderColor: alert.isActive && alert.severity == AlertSeverity.critical
          ? AppColors.danger.withValues(alpha: 0.35)
          : null,
      child: Row(
        children: [
          IconTile(
            icon: alert.icon,
            color: alert.iconColor,
            background: alert.iconBackground,
            size: 48,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: DateFormatter.relative(alert.timestamp),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: alert.severityColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      TextSpan(text: alert.message),
                    ],
                  ),
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onBackground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (alert.zone != null) 'Zone : ${alert.zone!.label}',
                    alert.isResolved ? 'Résolue' : 'En cours',
                  ].join(' • '),
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (alert.isActive && onResolve != null) ...[
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: onResolve,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.surfaceContainer,
                foregroundColor: AppColors.primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.task_alt, size: 18),
              label: const Text('Résoudre'),
            ),
          ],
        ],
      ),
    );
  }
}
