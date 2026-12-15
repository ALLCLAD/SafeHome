import '../entities/alert.dart';
import '../entities/incident_type.dart';
import '../repositories/security_repository.dart';

class SimulateIncidentUseCase {
  const SimulateIncidentUseCase(this._repository);

  final SecurityRepository _repository;

  Future<Alert> call(IncidentType incident) =>
      _repository.simulateIncident(incident);
}
