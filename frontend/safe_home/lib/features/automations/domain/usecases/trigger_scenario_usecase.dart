import '../entities/preset_scenario.dart';
import '../repositories/automation_repository.dart';

class TriggerScenarioUseCase {
  const TriggerScenarioUseCase(this._repository);

  final AutomationRepository _repository;

  Future<ScenarioResult> call(PresetScenario scenario) =>
      _repository.triggerScenario(scenario);
}
