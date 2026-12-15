import '../repositories/security_repository.dart';

class ResolveAllAlertsUseCase {
  const ResolveAllAlertsUseCase(this._repository);

  final SecurityRepository _repository;

  Future<int> call() => _repository.resolveAllAlerts();
}
