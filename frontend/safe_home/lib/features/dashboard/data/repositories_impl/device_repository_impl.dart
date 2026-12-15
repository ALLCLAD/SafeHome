import '../../../../core/network/api_guard.dart';
import '../../domain/entities/device.dart';
import '../../domain/repositories/device_repository.dart';
import '../datasources/device_remote_datasource.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  const DeviceRepositoryImpl(this._remote);

  final DeviceRemoteDataSource _remote;

  @override
  Future<List<Device>> getDevices() => guardApiCall(_remote.getDevices);

  @override
  Future<Device> sendCommand(int deviceId, Map<String, Object?> state) =>
      guardApiCall(() => _remote.sendCommand(deviceId, state));
}
