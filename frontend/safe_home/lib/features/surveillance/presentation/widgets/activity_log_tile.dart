import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../domain/entities/alert.dart';

/// Ligne du journal d'activité : heure, message, pièce et action
/// « Résoudre » pour une alerte encore active.
class ActivityLogTile extends StatelessWidget {
  const ActivityLogTile({super.key, required this.alert, this.onResolve});

  final Alert alert;
  final VoidCallback? onResolve;

  @override
  Widget build(BuildContext context) {
    final (icon, color, background) = _visuals();
    return SafeCard(
      padding: const EdgeInsets.all(18),
      borderColor: alert.isActive && alert.severity == AlertSeverity.critical
          ? AppColors.danger.withValues(alpha: 0.35)
          : null,
      child: Row(
        children: [
          IconTile(icon: icon, color: color, background: background, size: 48),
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
                              color: _dotColor,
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

  Color get _dotColor => switch (alert.severity) {
    AlertSeverity.critical => AppColors.danger,
    AlertSeverity.warning => AppColors.warning,
    AlertSeverity.info => AppColors.accent,
  };

  (IconData, Color, Color) _visuals() {
    final message = alert.message.toLowerCase();
    final icon = message.contains('fumée') || message.contains('incendie')
        ? Icons.local_fire_department_outlined
        : message.contains('eau') || message.contains('fuite')
        ? Icons.water_drop_outlined
        : message.contains('mouvement') || message.contains('intrusion')
        ? Icons.center_focus_strong_outlined
        : message.contains('urgence')
        ? Icons.gpp_maybe_outlined
        : Icons.verified_user_outlined;

    if (alert.isResolved) {
      return (icon, AppColors.primaryContainer, AppColors.surfaceContainer);
    }
    return switch (alert.severity) {
      AlertSeverity.critical => (
        icon,
        AppColors.error,
        AppColors.dangerSurface,
      ),
      AlertSeverity.warning => (
        icon,
        AppColors.onWarningSurface,
        AppColors.warningSurface,
      ),
      AlertSeverity.info => (
        icon,
        AppColors.primaryContainer,
        AppColors.surfaceContainer,
      ),
    };
  }
}
