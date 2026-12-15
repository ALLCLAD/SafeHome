import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../domain/entities/incident_type.dart';

/// Outils de démonstration : déclenchent des incidents simulés pour
/// observer la réaction du hub en temps réel.
class SimulationToolsCard extends StatelessWidget {
  const SimulationToolsCard({
    super.key,
    required this.onSimulate,
    this.running,
    this.enabled = true,
  });

  final ValueChanged<IncidentType> onSimulate;
  final IncidentType? running;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SafeCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconTile(icon: Icons.science_outlined, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Outils de démonstration & soutenance',
                  style: AppTextStyles.labelLg.copyWith(
                    fontSize: 15,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Testez les réactions en temps réel du hub domotique :',
            style: AppTextStyles.bodyMd.copyWith(color: AppColors.onBackground),
          ),
          const SizedBox(height: 14),
          for (final incident in IncidentType.values) ...[
            _SimulationButton(
              incident: incident,
              loading: running == incident,
              onPressed: enabled ? () => onSimulate(incident) : null,
            ),
            if (incident != IncidentType.values.last)
              const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _SimulationButton extends StatelessWidget {
  const _SimulationButton({
    required this.incident,
    required this.loading,
    required this.onPressed,
  });

  final IncidentType incident;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (incident) {
      IncidentType.waterLeak => (
        "Simuler Fuite d'Eau Cuisine",
        Icons.water_drop_outlined,
        AppColors.accent,
      ),
      IncidentType.smoke => (
        'Simuler Détection Fumée',
        Icons.local_fire_department_outlined,
        AppColors.error,
      ),
      IncidentType.intrusion => (
        'Simuler Intrusion Garage',
        Icons.notification_important_outlined,
        AppColors.error,
      ),
    };

    return Material(
      color: AppColors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: AppColors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: loading ? null : onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.onBackground,
                  ),
                ),
              ),
              if (loading)
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                const Icon(
                  Icons.play_circle_outline,
                  color: AppColors.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
