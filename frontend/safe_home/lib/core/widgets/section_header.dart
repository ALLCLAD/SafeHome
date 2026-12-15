import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Titre de section avec icône et élément de droite optionnels.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
    this.uppercase = false,
  });

  final String title;
  final IconData? icon;
  final Widget? trailing;

  /// Style « surtitre » (ex. « PIÈCES », « MODE CLIMATIQUE »).
  final bool uppercase;

  @override
  Widget build(BuildContext context) {
    final style = uppercase
        ? AppTextStyles.labelMd.copyWith(
            color: AppColors.onSurfaceVariant,
            letterSpacing: 1.2,
          )
        : AppTextStyles.headlineMd.copyWith(color: AppColors.onBackground);

    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 22, color: AppColors.primaryContainer),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(uppercase ? title.toUpperCase() : title, style: style),
        ),
        ?trailing,
      ],
    );
  }
}
