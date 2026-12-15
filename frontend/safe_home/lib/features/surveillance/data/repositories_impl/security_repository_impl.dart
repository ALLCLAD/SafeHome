import '../../../../core/network/api_guard.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/incident_type.dart';
import '../../domain/repositories/security_repository.dart';
import '../datasources/security_remote_datasource.dart';

class SecurityRepositoryImpl implements SecurityRepository {
  const SecurityRepositoryImpl(this._remote);

  final SecurityRemoteDataSource _remote;

  @override
  Future<List<Alert>> getAlerts() => guardApiCall(() async {
    final alerts = await _remote.getAlerts();
    return alerts..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  });

  @override
  Future<Alert> resolveAlert(int alertId) =>
      guardApiCall(() => _remote.resolveAlert(alertId));

  @override
  Future<Alert> triggerEmergencyLockdown() =>
      guardApiCall(_remote.triggerEmergency);

  @override
  Future<Alert> simulateIncident(IncidentType incident) =>
      guardApiCall(() => _remote.simulateIncident(incident));
}
