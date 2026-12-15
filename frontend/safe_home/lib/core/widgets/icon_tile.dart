import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Icône dans un carré arrondi teinté (40×40 par défaut), utilisée en
/// tête des cartes d'appareils, d'activité ou de réglages.
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.color = AppColors.primaryContainer,
    this.background = AppColors.surfaceContainerLow,
    this.size = 44,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(icon, color: color, size: size * 0.52),
    );
  }
}
