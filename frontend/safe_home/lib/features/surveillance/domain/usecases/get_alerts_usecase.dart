import '../entities/alert.dart';
import '../repositories/security_repository.dart';

class GetAlertsUseCase {
  const GetAlertsUseCase(this._repository);

  final SecurityRepository _repository;

  Future<List<Alert>> call() => _repository.getAlerts();
}
