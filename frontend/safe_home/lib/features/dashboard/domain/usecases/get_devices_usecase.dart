import '../entities/device.dart';
import '../repositories/device_repository.dart';

class GetDevicesUseCase {
  const GetDevicesUseCase(this._repository);

  final DeviceRepository _repository;

  Future<List<Device>> call() => _repository.getDevices();
}
