import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Logo SafeHome compact pour les en-têtes : même emblème que l'écran de
/// connexion (bouclier plein + cadenas blanc dans un carré blanc arrondi)
/// suivi du logotype bicolore « Safe » / « Home ».
class SafeHomeLogo extends StatelessWidget {
  const SafeHomeLogo({super.key, this.emblemSize = 40, this.subtitle});

  final double emblemSize;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final scale = emblemSize / 80;
    return Semantics(
      label: 'SafeHome',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: emblemSize,
            height: emblemSize,
            decoration: BoxDecoration(
              color: AppColors.surfaceLowest,
              borderRadius: BorderRadius.circular(16 * scale),
              border: Border.all(
                color: AppColors.outlineVariant.withValues(alpha: 0.3),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryFixed.withValues(alpha: 0.45),
                  blurRadius: 18 * scale,
                  spreadRadius: 2 * scale,
                ),
                BoxShadow(
                  color: AppColors.shadow.withValues(alpha: 0.05),
                  blurRadius: 16 * scale,
                  offset: Offset(0, 4 * scale),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.shield,
                  size: 48 * scale,
                  color: AppColors.primaryContainer,
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: 2 * scale),
                  child: Icon(
                    Icons.lock_outline,
                    size: 20 * scale,
                    color: AppColors.surfaceLowest,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                    children: [
                      TextSpan(
                        text: 'Safe',
                        style: TextStyle(color: AppColors.primary),
                      ),
                      TextSpan(
                        text: 'Home',
                        style: TextStyle(color: AppColors.onBackground),
                      ),
                    ],
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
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
