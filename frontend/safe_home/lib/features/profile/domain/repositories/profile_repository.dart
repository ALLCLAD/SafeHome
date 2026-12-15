import '../entities/audit_entry.dart';
import '../entities/system_status.dart';

/// Informations système et traçabilité. Lève uniquement des `Failure`.
abstract interface class ProfileRepository {
  Future<SystemStatus> getSystemStatus();

  /// Journal d'audit, du plus récent au plus ancien.
  Future<List<AuditEntry>> getAuditLog();
}
