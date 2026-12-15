import '../entities/device.dart';
import '../entities/device_command.dart';
import '../repositories/device_repository.dart';

/// Applique une commande à un équipement en conservant le reste de son état.
class SendDeviceCommandUseCase {
  const SendDeviceCommandUseCase(this._repository);

  final DeviceRepository _repository;

  Future<Device> call(Device device, DeviceCommand command) =>
      _repository.sendCommand(device.id, command.applyTo(device));
}
