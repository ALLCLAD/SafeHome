import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../../surveillance/domain/entities/alert.dart';
import '../../../surveillance/presentation/widgets/alert_visuals.dart';

/// Une notification : titre (même libellé que la notification push),
/// message, pièce et heure. Pastille pour une alerte encore en cours.
class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.alert, required this.onTap});

  final Alert alert;
  final VoidCallback onTap;

  /// Titre envoyé par le backend dans la notification push.
  String get _title => alert.severity == AlertSeverity.critical
      ? 'Alerte critique'
      : 'Alerte SafeHome';

  @override
  Widget build(BuildContext context) {
    final unread = alert.isActive;
    return SafeCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      borderColor: unread && alert.severity == AlertSeverity.critical
          ? AppColors.danger.withValues(alpha: 0.35)
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(
            icon: alert.icon,
            color: alert.iconColor,
            background: alert.iconBackground,
            size: 44,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _title,
                        style: AppTextStyles.labelLg.copyWith(
                          color: AppColors.onBackground,
                          fontWeight: unread ? FontWeight.w700 : null,
                        ),
                      ),
                    ),
                    Text(
                      DateFormatter.relative(alert.timestamp),
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    if (unread) ...[
                      const SizedBox(width: 8),
                      Semantics(
                        label: 'En cours',
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: alert.severityColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  alert.message,
                  style: AppTextStyles.bodyMd.copyWith(
                    color: unread
                        ? AppColors.onBackground
                        : AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (alert.zone != null) alert.zone!.label,
                    alert.isResolved ? 'Résolue' : 'En cours',
                  ].join(' • '),
                  style: AppTextStyles.bodySm.copyWith(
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
