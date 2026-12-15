import '../../../../core/error/failures.dart';
import '../entities/routine.dart';
import '../repositories/automation_repository.dart';

/// Valide puis enregistre une nouvelle routine.
class CreateRoutineUseCase {
  const CreateRoutineUseCase(this._repository);

  static const int maxNameLength = 60;

  final AutomationRepository _repository;

  Future<Routine> call(RoutineDraft draft) {
    final name = draft.name.trim();
    if (name.isEmpty) {
      throw const ValidationFailure('Donnez un nom à la routine.');
    }
    if (name.length > maxNameLength) {
      throw const ValidationFailure(
        'Le nom ne doit pas dépasser $maxNameLength caractères.',
      );
    }
    if (draft.action.deviceId == null) {
      throw const ValidationFailure('Choisissez l\'équipement à piloter.');
    }
    return _repository.createRoutine(
      RoutineDraft(name: name, trigger: draft.trigger, action: draft.action),
    );
  }
}
