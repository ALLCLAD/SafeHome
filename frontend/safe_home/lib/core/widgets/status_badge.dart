import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Tonalités sémantiques des badges d'état (cf. `DESIGN.md`).
enum StatusTone {
  success(
    AppColors.successSurface,
    AppColors.onSuccessSurface,
    AppColors.success,
  ),
  warning(
    AppColors.warningSurface,
    AppColors.onWarningSurface,
    AppColors.warning,
  ),
  danger(AppColors.dangerSurface, AppColors.onDangerSurface, AppColors.danger),
  info(
    AppColors.surfaceContainerLow,
    AppColors.primaryContainer,
    AppColors.primaryContainer,
  );

  const StatusTone(this.background, this.foreground, this.dot);

  final Color background;
  final Color foreground;
  final Color dot;
}

/// Pastille d'état compacte : point de 8 px + libellé
/// (ex. « Sécurisé », « Fermé », « Actif »).
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.success,
    this.showDot = true,
  });

  final String label;
  final StatusTone tone;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: tone.dot,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSm.copyWith(
                color: tone.foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
