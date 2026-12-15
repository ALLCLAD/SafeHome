import '../entities/device.dart';

/// Accès aux équipements domotiques. Lève uniquement des `Failure`.
abstract interface class DeviceRepository {
  Future<List<Device>> getDevices();

  /// Envoie l'état complet [state] à l'équipement et renvoie sa nouvelle
  /// version confirmée par le serveur.
  Future<Device> sendCommand(int deviceId, Map<String, Object?> state);
}
