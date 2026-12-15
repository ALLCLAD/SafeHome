import '../../../dashboard/domain/entities/zone.dart';

/// Gravité d'une alerte (`AlertSeverity` côté backend).
enum AlertSeverity {
  info('INFO'),
  warning('WARNING'),
  critical('CRITICAL');

  const AlertSeverity(this.apiValue);

  final String apiValue;

  static AlertSeverity fromApi(String? value) {
    for (final severity in values) {
      if (severity.apiValue == value) return severity;
    }
    return AlertSeverity.info;
  }
}

/// Événement de sécurité (intrusion, fumée, fuite, urgence…).
class Alert {
  const Alert({
    required this.id,
    required this.severity,
    required this.message,
    required this.timestamp,
    required this.isResolved,
    this.zone,
  });

  final int id;
  final Zone? zone;
  final AlertSeverity severity;
  final String message;
  final DateTime timestamp;
  final bool isResolved;

  bool get isActive => !isResolved;
}
