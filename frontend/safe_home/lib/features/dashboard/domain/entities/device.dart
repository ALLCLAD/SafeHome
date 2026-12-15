import 'zone.dart';

/// Catégories d'équipements (`DeviceType` côté backend).
enum DeviceType {
  light('LIGHT', isActuator: true),
  lock('LOCK', isActuator: true),
  shutter('SHUTTER', isActuator: true),
  thermostat('THERMOSTAT', isActuator: true),
  smokeSensor('SMOKE_SENSOR'),
  waterLeakSensor('WATER_LEAK'),
  motionSensor('PIR');

  const DeviceType(this.apiValue, {this.isActuator = false});

  final String apiValue;

  /// Équipement commandable (sinon : capteur consultable).
  final bool isActuator;

  bool get isSensor => !isActuator;

  static DeviceType? fromApi(String? value) {
    for (final type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }
}

/// Modes du thermostat.
///
/// La maquette 3D et le backend ne connaissent que `AUTO` et `MANUAL` :
/// Éco et Confort sont des consignes préréglées en mode manuel.
enum ThermostatMode {
  auto('AUTO'),
  eco('MANUAL', presetTemperature: 19),
  comfort('MANUAL', presetTemperature: 21),
  manual('MANUAL');

  const ThermostatMode(this.apiValue, {this.presetTemperature});

  /// Valeur du champ `mode` envoyée au backend.
  final String apiValue;
  final double? presetTemperature;

  /// Mode affiché à partir de l'état (`mode` + consigne).
  static ThermostatMode fromState(Object? mode, double target) {
    switch (mode) {
      case 'AUTO':
        return ThermostatMode.auto;
      // Anciennes valeurs encore présentes en base
      case 'ECO':
        return ThermostatMode.eco;
      case 'COMFORT':
        return ThermostatMode.comfort;
    }
    for (final preset in [ThermostatMode.eco, ThermostatMode.comfort]) {
      if (preset.presetTemperature == target) return preset;
    }
    return ThermostatMode.manual;
  }
}

/// Équipement domotique et lecture typée de son état JSON
/// (ex. `{"state": "ON", "brightness": 80}`).
class Device {
  const Device({
    required this.id,
    required this.name,
    required this.zone,
    required this.type,
    required this.state,
    required this.isOnline,
    this.lastUpdated,
  });

  // Plage acceptée par la maquette 3D.
  static const double minTemperature = 12;
  static const double maxTemperature = 30;

  final int id;
  final String name;
  final Zone zone;
  final DeviceType type;
  final Map<String, Object?> state;
  final bool isOnline;
  final DateTime? lastUpdated;

  // Lumière
  bool get isOn => state['state'] == 'ON';
  int get brightness => _int('brightness', fallback: 100).clamp(0, 100);

  // Serrure / porte de garage : `state` = verrou, `open` = porte ouverte
  // (ex. `{"state": "UNLOCKED", "open": true}` renvoyé par la maquette 3D).
  bool get isOpen => state['open'] == true || state['state'] == 'OPEN';
  bool get isLocked =>
      !isOpen && state['state'] != 'UNLOCKED' && state['state'] != 'OPEN';
  bool get isGarageDoor => type == DeviceType.lock && zone == Zone.garage;

  /// Serrure de la porte d'entrée (zone Salon) : ouverture à distance.
  bool get isEntranceDoor => type == DeviceType.lock && zone == Zone.salon;

  // Volet : position = pourcentage d'ouverture (0 = fermé, 100 = ouvert)
  int get shutterPosition => _int('position', fallback: 0).clamp(0, 100);
  int get shutterClosedPercent => 100 - shutterPosition;

  // Thermostat
  double? get currentTemperature => _double('current_temp');
  double get targetTemperature =>
      _double('target_temp') ?? ThermostatMode.comfort.presetTemperature!;
  ThermostatMode get thermostatMode =>
      ThermostatMode.fromState(state['mode'], targetTemperature);
  bool get isHeating {
    final current = currentTemperature;
    return current != null && targetTemperature > current;
  }

  // Capteurs
  bool get isTriggered =>
      state['alert'] == true ||
      state['motion'] == true ||
      state['leak_detected'] == true;

  /// Un équipement « actif » consomme ou agit (lumière allumée, porte
  /// déverrouillée, volet ouvert, chauffage en marche).
  bool get isActive => switch (type) {
    DeviceType.light => isOn,
    DeviceType.lock => isOpen || !isLocked,
    DeviceType.shutter => shutterPosition > 0,
    DeviceType.thermostat => isHeating,
    _ => isTriggered,
  };

  Device copyWith({Map<String, Object?>? state, bool? isOnline}) => Device(
    id: id,
    name: name,
    zone: zone,
    type: type,
    state: state ?? this.state,
    isOnline: isOnline ?? this.isOnline,
    lastUpdated: lastUpdated,
  );

  int _int(String key, {required int fallback}) {
    final value = state[key];
    return value is num ? value.round() : fallback;
  }

  double? _double(String key) {
    final value = state[key];
    return value is num ? value.toDouble() : null;
  }
}
