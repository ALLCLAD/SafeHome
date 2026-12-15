import '../entities/audit_entry.dart';
import '../repositories/profile_repository.dart';

class GetAuditLogUseCase {
  const GetAuditLogUseCase(this._repository);

  final ProfileRepository _repository;

  Future<List<AuditEntry>> call() => _repository.getAuditLog();
}
