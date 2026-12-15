import '../entities/system_status.dart';
import '../repositories/profile_repository.dart';

class GetSystemStatusUseCase {
  const GetSystemStatusUseCase(this._repository);

  final ProfileRepository _repository;

  Future<SystemStatus> call() => _repository.getSystemStatus();
}
