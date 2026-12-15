import '../entities/alert.dart';
import '../entities/incident_type.dart';

/// Alertes et actions de sécurité. Lève uniquement des `Failure`.
abstract interface class SecurityRepository {
  /// Alertes triées de la plus récente à la plus ancienne.
  Future<List<Alert>> getAlerts();

  Future<Alert> resolveAlert(int alertId);

  /// Résout toutes les alertes actives ; renvoie leur nombre.
  Future<int> resolveAllAlerts();

  /// Verrouille immédiatement toutes les serrures et déclenche l'alarme.
  Future<Alert> triggerEmergencyLockdown();

  Future<Alert> simulateIncident(IncidentType incident);
}
