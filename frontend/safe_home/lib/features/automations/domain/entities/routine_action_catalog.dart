import '../../../dashboard/domain/entities/device.dart';
import '../../../dashboard/domain/entities/device_command.dart';
import 'routine.dart';

/// Action proposée dans le créateur : [verb] pour la puce de sélection,
/// [action] (libellé complet + état visé) pour l'enregistrement.
class RoutineActionOption {
  const RoutineActionOption({required this.verb, required this.action});

  final String verb;
  final RoutineAction action;
}

/// Actions proposées pour chaque type d'équipement dans le créateur de
/// routines. La commande stockée est l'état complet visé.
abstract final class RoutineActionCatalog {
  static List<RoutineActionOption> optionsFor(Device device) {
    RoutineActionOption option(
      String verb,
      DeviceCommand command, {
      String? label,
    }) => RoutineActionOption(
      verb: verb,
      action: RoutineAction(
        label: label ?? '$verb ${_lowerFirst(device.name)}',
        deviceId: device.id,
        command: command.applyTo(device),
      ),
    );

    return switch (device.type) {
      DeviceType.light => [
        option('Allumer', DeviceCommand.power(on: true)),
        option('Éteindre', DeviceCommand.power(on: false)),
      ],
      DeviceType.lock when device.isGarageDoor => [
        option('Fermer', DeviceCommand.garageDoor(open: false)),
        option('Ouvrir', DeviceCommand.garageDoor(open: true)),
      ],
      DeviceType.lock => [
        option('Verrouiller', DeviceCommand.lock(locked: true)),
        option('Déverrouiller', DeviceCommand.lock(locked: false)),
      ],
      DeviceType.shutter => [
        option('Fermer', DeviceCommand.shutter(0)),
        option('Ouvrir', DeviceCommand.shutter(100)),
      ],
      DeviceType.thermostat => [
        option(
          'Mode Éco',
          DeviceCommand.thermostatMode(ThermostatMode.eco),
          label: '${device.name} en mode Éco (19°C)',
        ),
        option(
          'Mode Confort',
          DeviceCommand.thermostatMode(ThermostatMode.comfort),
          label: '${device.name} en mode Confort (21°C)',
        ),
        option(
          'Mode Auto',
          DeviceCommand.thermostatMode(ThermostatMode.auto),
          label: '${device.name} en mode Auto',
        ),
      ],
      _ => const [],
    };
  }

  /// Déclencheur associé à un capteur.
  static EventTrigger triggerFor(Device sensor) => EventTrigger(
    label: '${_eventLabel(sensor.type)} • ${sensor.zone.label}',
    sensorId: sensor.id,
    sensorType: sensor.type,
  );

  static String _eventLabel(DeviceType type) => switch (type) {
    DeviceType.smokeSensor => 'Détection fumée',
    DeviceType.waterLeakSensor => 'Fuite d\'eau',
    DeviceType.motionSensor => 'Détection mouvement',
    _ => 'Événement',
  };

  static String _lowerFirst(String value) =>
      value.isEmpty ? value : value[0].toLowerCase() + value.substring(1);
}
