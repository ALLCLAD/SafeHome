import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/preset_scenario.dart';

/// Présentation des scénarios « 1 clic » (titre, description, icône).
extension ScenarioVisuals on PresetScenario {
  String get title => switch (this) {
    PresetScenario.departure => 'Départ',
    PresetScenario.night => 'Bonne Nuit',
    PresetScenario.fireSafety => 'Évacuation',
  };

  String get description => switch (this) {
    PresetScenario.departure =>
      'Éteint toutes les lumières, arme les capteurs, ferme le garage.',
    PresetScenario.night =>
      'Verrouille l\'entrée, éteint salon et cuisine, ferme le garage.',
    PresetScenario.fireSafety =>
      'Déverrouille l\'entrée et ouvre les volets pour évacuer.',
  };

  IconData get icon => switch (this) {
    PresetScenario.departure => Icons.directions_car_outlined,
    PresetScenario.night => Icons.dark_mode_outlined,
    PresetScenario.fireSafety => Icons.local_fire_department_outlined,
  };

  Color get iconColor => switch (this) {
    PresetScenario.departure => const Color(0xFFEA580C),
    PresetScenario.night => AppColors.primaryContainer,
    PresetScenario.fireSafety => AppColors.error,
  };

  Color get iconBackground => switch (this) {
    PresetScenario.departure => const Color(0xFFFFF7ED),
    PresetScenario.night => AppColors.surfaceContainer,
    PresetScenario.fireSafety => AppColors.dangerSurface,
  };
}
