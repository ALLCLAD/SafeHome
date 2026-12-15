import 'device.dart';

/// Indicateurs agrégés de l'accueil (« 3 appareils allumés • 22.5°C »).
class HomeSummary {
  const HomeSummary({
    required this.activeActuators,
    required this.onlineDevices,
    required this.totalDevices,
    this.averageTemperature,
  });

  factory HomeSummary.fromDevices(List<Device> devices) {
    final temperatures = [
      for (final device in devices)
        if (device.type == DeviceType.thermostat) ?device.currentTemperature,
    ];
    return HomeSummary(
      activeActuators: devices
          .where((d) => d.type.isActuator && d.isActive)
          .length,
      onlineDevices: devices.where((d) => d.isOnline).length,
      totalDevices: devices.length,
      averageTemperature: temperatures.isEmpty
          ? null
          : temperatures.reduce((a, b) => a + b) / temperatures.length,
    );
  }

  final int activeActuators;
  final int onlineDevices;
  final int totalDevices;
  final double? averageTemperature;

  bool get allOnline => onlineDevices == totalDevices;
}
