import '../entities/alert.dart';
import '../repositories/security_repository.dart';

class TriggerEmergencyLockdownUseCase {
  const TriggerEmergencyLockdownUseCase(this._repository);

  final SecurityRepository _repository;

  Future<Alert> call() => _repository.triggerEmergencyLockdown();
}
