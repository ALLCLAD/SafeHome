import '../repositories/automation_repository.dart';

class DeleteRoutineUseCase {
  const DeleteRoutineUseCase(this._repository);

  final AutomationRepository _repository;

  Future<void> call(int routineId) => _repository.deleteRoutine(routineId);
}
