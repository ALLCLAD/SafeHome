import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// En-tête de marque SafeHome avec emblème bouclier et accroche.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.surfaceLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.outlineVariant.withValues(alpha: 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryFixed.withValues(alpha: 0.45),
                blurRadius: 18,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.shield,
                size: 48,
                color: AppColors.primaryContainer,
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 2),
                child: Icon(
                  Icons.lock_outline,
                  size: 20,
                  color: AppColors.surfaceLowest,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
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
        const SizedBox(height: 2),
        const Text(
          'SÉCURITÉ & DOMOTIQUE',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(height: 8),
        const SizedBox(
          width: 270,
          child: Text(
            'Vivez serein, votre maison est protégée',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
