import '../entities/preset_scenario.dart';
import '../entities/routine.dart';

/// Routines et scénarios. Lève uniquement des `Failure`.
abstract interface class AutomationRepository {
  Future<List<Routine>> getRoutines();
  Future<Routine> createRoutine(RoutineDraft draft);

  /// Inverse l'état actif/inactif et renvoie la routine mise à jour.
  Future<Routine> toggleRoutine(int routineId);
  Future<void> deleteRoutine(int routineId);
  Future<ScenarioResult> triggerScenario(PresetScenario scenario);
}
