import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/alert.dart';

/// Apparence d'une alerte, partagée par la liste, le détail et la bannière.
extension AlertVisuals on Alert {
  IconData get icon {
    final text = message.toLowerCase();
    if (text.contains('fumée') || text.contains('incendie')) {
      return Icons.local_fire_department_outlined;
    }
    if (text.contains('eau') || text.contains('fuite')) {
      return Icons.water_drop_outlined;
    }
    if (text.contains('mouvement') || text.contains('intrusion')) {
      return Icons.center_focus_strong_outlined;
    }
    if (text.contains('urgence')) return Icons.gpp_maybe_outlined;
    return Icons.verified_user_outlined;
  }

  String get severityLabel => switch (severity) {
    AlertSeverity.critical => 'Critique',
    AlertSeverity.warning => 'Avertissement',
    AlertSeverity.info => 'Information',
  };

  Color get severityColor => switch (severity) {
    AlertSeverity.critical => AppColors.danger,
    AlertSeverity.warning => AppColors.warning,
    AlertSeverity.info => AppColors.accent,
  };

  Color get iconColor {
    if (isResolved) return AppColors.primaryContainer;
    return switch (severity) {
      AlertSeverity.critical => AppColors.error,
      AlertSeverity.warning => AppColors.onWarningSurface,
      AlertSeverity.info => AppColors.primaryContainer,
    };
  }

  Color get iconBackground {
    if (isResolved) return AppColors.surfaceContainer;
    return switch (severity) {
      AlertSeverity.critical => AppColors.dangerSurface,
      AlertSeverity.warning => AppColors.warningSurface,
      AlertSeverity.info => AppColors.surfaceContainer,
    };
  }
}
