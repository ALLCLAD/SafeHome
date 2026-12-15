import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/zone.dart';

/// Puces de filtrage par pièce (« Tous », « Salon », …), défilement horizontal.
class ZoneFilterBar extends StatelessWidget {
  const ZoneFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Zone? selected;
  final ValueChanged<Zone?> onSelected;

  @override
  Widget build(BuildContext context) {
    final options = <(Zone?, String)>[
      (null, 'Tous'),
      for (final zone in Zone.values) (zone, zone.label),
    ];

    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final (zone, label) = options[index];
          return _ZoneChip(
            label: label,
            selected: zone == selected,
            onTap: () => onSelected(zone),
          );
        },
      ),
    );
  }
}

class _ZoneChip extends StatelessWidget {
  const _ZoneChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.primaryContainer : AppColors.surfaceLowest,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected
                ? AppColors.primaryContainer
                : AppColors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Center(
              child: Text(
                label,
                style: AppTextStyles.labelLg.copyWith(
                  color: selected
                      ? AppColors.onPrimary
                      : AppColors.onBackground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
