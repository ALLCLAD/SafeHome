import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Boutons « − / + » de réglage de la consigne par pas de 0,5 °C.
class TemperatureStepper extends StatelessWidget {
  const TemperatureStepper({
    super.key,
    required this.onDecrease,
    required this.onIncrease,
  });

  static const double step = 0.5;

  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _RoundButton(
          icon: Icons.remove,
          tooltip: 'Baisser la consigne',
          filled: false,
          onPressed: onDecrease,
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                'Ajuster par 0.5°C',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onBackground,
                ),
              ),
              Text(
                'Plage idéale 19° - 23°',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        _RoundButton(
          icon: Icons.add,
          tooltip: 'Augmenter la consigne',
          filled: true,
          onPressed: onIncrease,
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.filled,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final bool filled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      iconSize: 26,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(64),
        backgroundColor: filled
            ? AppColors.primaryContainer
            : AppColors.surfaceLowest,
        foregroundColor: filled ? AppColors.onPrimary : AppColors.onBackground,
        side: filled ? null : const BorderSide(color: AppColors.outlineVariant),
        elevation: filled ? 3 : 0,
        shadowColor: AppColors.primaryContainer.withValues(alpha: 0.4),
      ),
      icon: Icon(icon),
    );
  }
}
