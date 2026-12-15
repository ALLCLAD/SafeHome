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

/// Modes du thermostat ; les modes préréglés imposent une consigne.
enum ThermostatMode {
  eco('ECO', presetTemperature: 19),
  comfort('COMFORT', presetTemperature: 21),
  manual('MANUAL'),
  off('OFF');

  const ThermostatMode(this.apiValue, {this.presetTemperature});

  final String apiValue;
  final double? presetTemperature;

  static ThermostatMode fromApi(Object? value) {
    for (final mode in values) {
      if (mode.apiValue == value) return mode;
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

  static const double minTemperature = 7;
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

  // Serrure / porte de garage
  bool get isLocked => state['state'] != 'UNLOCKED';
  bool get isGarageDoor => type == DeviceType.lock && zone == Zone.garage;

  // Volet : position = pourcentage d'ouverture (0 = fermé, 100 = ouvert)
  int get shutterPosition => _int('position', fallback: 0).clamp(0, 100);
  int get shutterClosedPercent => 100 - shutterPosition;

  // Thermostat
  double? get currentTemperature => _double('current_temp');
  double get targetTemperature =>
      _double('target_temp') ?? ThermostatMode.comfort.presetTemperature!;
  ThermostatMode get thermostatMode => ThermostatMode.fromApi(state['mode']);
  bool get isHeating {
    final current = currentTemperature;
    return thermostatMode != ThermostatMode.off &&
        current != null &&
        targetTemperature > current;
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
    DeviceType.lock => !isLocked,
    DeviceType.shutter => shutterPosition > 0,
    DeviceType.thermostat => thermostatMode != ThermostatMode.off,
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
