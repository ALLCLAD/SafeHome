import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/device.dart';
import 'thermostat_labels.dart';

/// Sélecteur des 4 modes climatiques (Éco, Confort, Manuel, Arrêt).
class ThermostatModeSelector extends StatelessWidget {
  const ThermostatModeSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ThermostatMode selected;
  final ValueChanged<ThermostatMode> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final mode in ThermostatMode.values) ...[
          if (mode != ThermostatMode.values.first) const SizedBox(width: 10),
          Expanded(
            child: _ModeButton(
              mode: mode,
              selected: mode == selected,
              onTap: () => onSelected(mode),
            ),
          ),
        ],
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final ThermostatMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? AppColors.onPrimary
        : mode == ThermostatMode.eco
        ? AppColors.tertiaryContainer
        : AppColors.onBackground;

    return Semantics(
      selected: selected,
      button: true,
      label: 'Mode ${mode.label}',
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.primaryContainer : AppColors.surfaceLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected
                ? AppColors.primaryFixed
                : AppColors.outlineVariant.withValues(alpha: 0.5),
            width: selected ? 3 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(mode.icon, color: foreground, size: 24),
                const SizedBox(height: 6),
                Text(
                  mode.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelMd.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
