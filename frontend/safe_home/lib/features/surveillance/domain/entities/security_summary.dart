import '../../../dashboard/domain/entities/device.dart';
import 'alert.dart';

/// État de sécurité global de la maison.
class SecuritySummary {
  const SecuritySummary({
    required this.activeAlerts,
    required this.criticalAlerts,
    required this.activeSensors,
    required this.totalSensors,
  });

  factory SecuritySummary.from({
    required List<Alert> alerts,
    required List<Device> devices,
  }) {
    final active = alerts.where((alert) => alert.isActive).toList();
    final sensors = devices.where((device) => device.type.isSensor).toList();
    return SecuritySummary(
      activeAlerts: active.length,
      criticalAlerts: active
          .where((alert) => alert.severity == AlertSeverity.critical)
          .length,
      activeSensors: sensors.where((sensor) => sensor.isOnline).length,
      totalSensors: sensors.length,
    );
  }

  final int activeAlerts;
  final int criticalAlerts;
  final int activeSensors;
  final int totalSensors;

  bool get isSecure => activeAlerts == 0;
}
