import '../../../../core/network/api_exception.dart';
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
  Future<int> resolveAllAlerts() => guardApiCall(() async {
    try {
      return await _remote.resolveAllAlerts();
    } on ApiException catch (error) {
      final status = error.statusCode;
      if (error.isNetworkError || status == 401 || status == 403) rethrow;
      // Backend sans `/alerts/resolve-all` : résolution une par une.
      final active = (await _remote.getAlerts()).where((a) => a.isActive);
      for (final alert in active) {
        await _remote.resolveAlert(alert.id);
      }
      return active.length;
    }
  });

  @override
  Future<Alert> triggerEmergencyLockdown() =>
      guardApiCall(_remote.triggerEmergency);

  @override
  Future<Alert> simulateIncident(IncidentType incident) =>
      guardApiCall(() => _remote.simulateIncident(incident));
}
