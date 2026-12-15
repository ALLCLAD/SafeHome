import '../../../dashboard/domain/entities/zone.dart';
import 'alert.dart';

/// Incidents simulables pour les démonstrations. Le message contient le
/// mot-clé qui permet au backend d'identifier le capteur concerné.
enum IncidentType {
  waterLeak(
    zone: Zone.cuisine,
    severity: AlertSeverity.warning,
    message: "Fuite d'eau détectée en cuisine",
  ),
  smoke(
    zone: Zone.cuisine,
    severity: AlertSeverity.critical,
    message: 'Fumée détectée en cuisine',
  ),
  intrusion(
    zone: Zone.garage,
    severity: AlertSeverity.critical,
    message: 'Intrusion détectée dans le garage',
  );

  const IncidentType({
    required this.zone,
    required this.severity,
    required this.message,
  });

  final Zone zone;
  final AlertSeverity severity;
  final String message;
}
