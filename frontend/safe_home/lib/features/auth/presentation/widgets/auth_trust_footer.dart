import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Pied de page affichant le badge de chiffrement et la mention légale.
class AuthTrustFooter extends StatelessWidget {
  const AuthTrustFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: AppColors.outlineVariant.withValues(alpha: 0.2),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon(
              //   Icons.verified_user,
              //   size: 14,
              //   color: AppColors.tertiaryContainer,
              // ),
              SizedBox(width: 6),
              // Text(
              //   'Chiffrement de bout en bout AES-256 certifié',
              //   style: TextStyle(
              //     fontSize: 11,
              //     fontWeight: FontWeight.w500,
              //     color: AppColors.onSurfaceVariant,
              //   ),
              // ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // const Text(
        //   //'SafeHome France © 2025 • Système certifié NF&A2P',
        //   textAlign: TextAlign.center,
        //   style: TextStyle(
        //     fontSize: 10,
        //     fontWeight: FontWeight.w500,
        //     color: AppColors.outline,
        //   ),
        // ),
      ],
    );
  }
}
