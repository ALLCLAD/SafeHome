import '../../../../core/network/api_guard.dart';
import '../../domain/entities/preset_scenario.dart';
import '../../domain/entities/routine.dart';
import '../../domain/repositories/automation_repository.dart';
import '../datasources/automation_remote_datasource.dart';

class AutomationRepositoryImpl implements AutomationRepository {
  const AutomationRepositoryImpl(this._remote);

  final AutomationRemoteDataSource _remote;

  @override
  Future<List<Routine>> getRoutines() => guardApiCall(_remote.getRoutines);

  @override
  Future<Routine> createRoutine(RoutineDraft draft) =>
      guardApiCall(() => _remote.createRoutine(draft));

  @override
  Future<Routine> toggleRoutine(int routineId) =>
      guardApiCall(() => _remote.toggleRoutine(routineId));

  @override
  Future<void> deleteRoutine(int routineId) =>
      guardApiCall(() => _remote.deleteRoutine(routineId));

  @override
  Future<ScenarioResult> triggerScenario(PresetScenario scenario) =>
      guardApiCall(() => _remote.triggerScenario(scenario));
}
