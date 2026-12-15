/// Scénarios « 1 clic » préconfigurés côté serveur (`PresetScenario`).
enum PresetScenario {
  /// Éteint les lumières, ferme le garage, baisse le volet, arme la détection.
  departure('DEPART_ABSENCE'),

  /// Éteint salon/cuisine, verrouille l'entrée et ferme le garage.
  night('NUIT'),

  /// Déverrouille l'entrée et ouvre le volet pour faciliter l'évacuation.
  fireSafety('SECURITE_INCENDIE');

  const PresetScenario(this.apiValue);

  final String apiValue;
}

/// Compte rendu d'exécution d'un scénario.
class ScenarioResult {
  const ScenarioResult({required this.message, required this.actionsApplied});

  final String message;
  final List<String> actionsApplied;
}
