import 'device.dart';

/// Modifications d'état à appliquer à un équipement.
///
/// Le backend remplace l'état complet à chaque commande : les changements
/// sont donc fusionnés avec l'état courant ([applyTo]) pour ne rien perdre
/// (ex. la luminosité lors d'un allumage).
class DeviceCommand {
  const DeviceCommand(this.changes);

  factory DeviceCommand.power({required bool on}) =>
      DeviceCommand({'state': on ? 'ON' : 'OFF'});

  factory DeviceCommand.brightness(int value) {
    final level = value.clamp(0, 100);
    return DeviceCommand({
      'brightness': level,
      'state': level > 0 ? 'ON' : 'OFF',
    });
  }

  factory DeviceCommand.lock({required bool locked}) =>
      DeviceCommand({'state': locked ? 'LOCKED' : 'UNLOCKED'});

  /// Porte (garage ou entrée) : l'ouverture la déverrouille, la fermeture la
  /// verrouille (contrat de la maquette 3D : `OPEN` / `LOCKED`).
  factory DeviceCommand.door({required bool open}) => DeviceCommand(
    open
        ? const {'state': 'OPEN', 'open': true}
        : const {'state': 'LOCKED', 'open': false},
  );

  /// [position] : pourcentage d'ouverture (0 = fermé).
  factory DeviceCommand.shutter(int position) =>
      DeviceCommand({'position': position.clamp(0, 100)});

  factory DeviceCommand.targetTemperature(double value) => DeviceCommand({
    'target_temp': _roundToHalf(
      value.clamp(Device.minTemperature, Device.maxTemperature),
    ),
    'mode': ThermostatMode.manual.apiValue,
  });

  factory DeviceCommand.thermostatMode(ThermostatMode mode) => DeviceCommand({
    'mode': mode.apiValue,
    if (mode.presetTemperature != null) 'target_temp': mode.presetTemperature,
  });

  final Map<String, Object?> changes;

  /// Nouvel état complet de [device] une fois la commande appliquée.
  Map<String, Object?> applyTo(Device device) => {...device.state, ...changes};

  static double _roundToHalf(num value) => (value * 2).round() / 2;
}
