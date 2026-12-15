import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../domain/entities/audit_entry.dart';

/// Ligne du journal d'audit : action traduite, cible, auteur et date.
class AuditEntryTile extends StatelessWidget {
  const AuditEntryTile({super.key, required this.entry});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = describe(entry.action);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon: icon, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.onBackground,
                  ),
                ),
                if (entry.target case final target? when target.isNotEmpty)
                  Text(
                    target,
                    style: AppTextStyles.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  '${DateFormatter.relative(entry.timestamp)} • '
                  '${entry.isSystem ? 'Système' : entry.actor}',
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.outline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Libellé français et icône d'un code d'action backend.
  static (String, IconData) describe(String action) {
    if (action.startsWith('COMMAND_')) {
      final device = switch (action.substring('COMMAND_'.length)) {
        'LIGHT' => 'éclairage',
        'LOCK' => 'serrure',
        'SHUTTER' => 'volet',
        'THERMOSTAT' => 'thermostat',
        _ => 'équipement',
      };
      return ('Commande $device', Icons.touch_app_outlined);
    }
    return switch (action) {
      'CONNEXION' => ('Connexion', Icons.login),
      'ACTIVATION_SCENARIO' => ('Scénario activé', Icons.bolt_outlined),
      'ALERTE_RESOLUE' => ('Alerte résolue', Icons.task_alt),
      'ALERTE_CAPTEUR' => ('Alerte capteur', Icons.sensors),
      'BOUTON_URGENCE_DECLENCHE' => (
        'Verrouillage d\'urgence',
        Icons.gpp_maybe_outlined,
      ),
      'SIMULATION_INCIDENT' => ('Incident simulé', Icons.science_outlined),
      'CREATION_ROUTINE' => ('Routine créée', Icons.add_task),
      'MODIFICATION_ROUTINE' => ('Routine modifiée', Icons.edit_outlined),
      'SUPPRESSION_ROUTINE' => ('Routine supprimée', Icons.delete_outline),
      'EXECUTION_ROUTINE' => ('Routine exécutée', Icons.play_arrow_outlined),
      'TOGGLE_ROUTINE_ACTIVEE' => ('Routine activée', Icons.toggle_on_outlined),
      'TOGGLE_ROUTINE_DESACTIVEE' => (
        'Routine désactivée',
        Icons.toggle_off_outlined,
      ),
      _ => (action.replaceAll('_', ' ').toLowerCase(), Icons.history),
    };
  }
}
