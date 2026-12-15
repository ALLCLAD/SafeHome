import '../../domain/entities/audit_entry.dart';

/// Conversion du DTO `AuditLogResponse`.
abstract final class AuditEntryModel {
  static AuditEntry fromJson(Map<String, dynamic> json) {
    final timestamp = json['timestamp'] as String?;
    return AuditEntry(
      id: (json['id'] as num).toInt(),
      actor: (json['userEmail'] as String?) ?? 'Système',
      action: (json['action'] as String?) ?? 'ACTION',
      target: json['targetDevice'] as String?,
      timestamp:
          (timestamp == null ? null : DateTime.tryParse(timestamp)) ??
          DateTime.now(),
    );
  }
}
