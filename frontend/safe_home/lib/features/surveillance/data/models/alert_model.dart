import '../../../dashboard/domain/entities/zone.dart';
import '../../domain/entities/alert.dart';

/// Conversion du DTO `AlertResponse`.
abstract final class AlertModel {
  static Alert fromJson(Map<String, dynamic> json) {
    final timestamp = json['timestamp'] as String?;
    return Alert(
      id: (json['id'] as num).toInt(),
      zone: Zone.fromApi(json['zone'] as String?),
      severity: AlertSeverity.fromApi(json['severity'] as String?),
      message: (json['message'] as String?) ?? 'Alerte',
      timestamp:
          (timestamp == null ? null : DateTime.tryParse(timestamp)) ??
          DateTime.now(),
      isResolved: (json['isResolved'] as bool?) ?? false,
    );
  }
}
