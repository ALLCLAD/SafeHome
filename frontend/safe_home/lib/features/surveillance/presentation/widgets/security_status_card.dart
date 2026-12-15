import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/security_summary.dart';

/// Carte « héros » du centre de sécurité : bouclier, état et capteurs.
class SecurityStatusCard extends StatelessWidget {
  const SecurityStatusCard({super.key, required this.summary});

  final SecuritySummary summary;

  @override
  Widget build(BuildContext context) {
    final secure = summary.isSecure;
    final accent = secure ? AppColors.tertiaryContainer : AppColors.error;
    final halo = secure ? AppColors.successSurface : AppColors.dangerSurface;
    final anomalies = summary.activeAlerts;

    return SafeCard(
      borderRadius: 20,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      child: Column(
        children: [
          SizedBox.square(
            dimension: 112,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: halo,
                    border: Border.all(
                      color: accent.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      secure ? Icons.shield_outlined : Icons.gpp_maybe_outlined,
                      size: 52,
                      color: accent,
                    ),
                  ),
                ),
                Positioned(
                  right: 6,
                  bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLowest,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Icon(
                      secure ? Icons.lock_outline : Icons.priority_high,
                      size: 18,
                      color: AppColors.onBackground,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          StatusBadge(
            label: secure
                ? 'Maison entièrement sécurisée'
                : '$anomalies alerte${anomalies > 1 ? 's' : ''} en cours',
            tone: secure ? StatusTone.success : StatusTone.danger,
          ),
          const SizedBox(height: 10),
          Text(
            '$anomalies anomalie${anomalies > 1 ? 's' : ''} détectée${anomalies > 1 ? 's' : ''}'
            ' • ${summary.activeSensors} capteur${summary.activeSensors > 1 ? 's' : ''} '
            'actif${summary.activeSensors > 1 ? 's' : ''}',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
