import '../entities/alert.dart';
import '../repositories/security_repository.dart';

class ResolveAlertUseCase {
  const ResolveAlertUseCase(this._repository);

  final SecurityRepository _repository;

  Future<Alert> call(int alertId) => _repository.resolveAlert(alertId);
}
