import '../../../../core/network/api_guard.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/entities/system_status.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Future<SystemStatus> getSystemStatus() =>
      guardApiCall(_remote.getSystemStatus);

  @override
  Future<List<AuditEntry>> getAuditLog() => guardApiCall(() async {
    final entries = await _remote.getAuditLog();
    return entries..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  });
}
