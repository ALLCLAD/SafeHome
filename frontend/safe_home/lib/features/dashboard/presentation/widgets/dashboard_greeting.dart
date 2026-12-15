import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/home_summary.dart';

/// « Bonjour, Alex 👋 » et résumé de la maison.
class DashboardGreeting extends StatelessWidget {
  const DashboardGreeting({super.key, required this.firstName, this.summary});

  final String firstName;
  final HomeSummary? summary;

  @override
  Widget build(BuildContext context) {
    final summary = this.summary;
    final parts = <String>[
      if (summary != null)
        '${summary.activeActuators} appareil${summary.activeActuators > 1 ? 's' : ''} '
            'allumé${summary.activeActuators > 1 ? 's' : ''}',
      if (summary?.averageTemperature case final temperature?)
        '${temperature.toStringAsFixed(1)}°C moyen',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bonjour, $firstName 👋',
          style: AppTextStyles.headlineXlMobile.copyWith(
            fontSize: 30,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: AppColors.onBackground,
          ),
        ),
        if (parts.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  parts.join(' • '),
                  style: AppTextStyles.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
