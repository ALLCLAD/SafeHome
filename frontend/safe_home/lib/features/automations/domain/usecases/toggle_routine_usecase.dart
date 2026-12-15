import '../entities/routine.dart';
import '../repositories/automation_repository.dart';

class ToggleRoutineUseCase {
  const ToggleRoutineUseCase(this._repository);

  final AutomationRepository _repository;

  Future<Routine> call(int routineId) => _repository.toggleRoutine(routineId);
}
