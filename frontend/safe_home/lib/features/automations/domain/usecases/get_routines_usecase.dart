import '../entities/routine.dart';
import '../repositories/automation_repository.dart';

class GetRoutinesUseCase {
  const GetRoutinesUseCase(this._repository);

  final AutomationRepository _repository;

  Future<List<Routine>> call() => _repository.getRoutines();
}
