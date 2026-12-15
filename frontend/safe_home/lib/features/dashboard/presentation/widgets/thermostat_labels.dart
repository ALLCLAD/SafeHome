import 'package:flutter/material.dart';

import '../../domain/entities/device.dart';

/// Libellés et icônes des modes de thermostat.
extension ThermostatModeLabels on ThermostatMode {
  String get label => switch (this) {
    ThermostatMode.eco => 'Éco',
    ThermostatMode.comfort => 'Confort',
    ThermostatMode.manual => 'Manuel',
    ThermostatMode.off => 'Arrêt',
  };

  IconData get icon => switch (this) {
    ThermostatMode.eco => Icons.eco_outlined,
    ThermostatMode.comfort => Icons.local_fire_department_outlined,
    ThermostatMode.manual => Icons.tune,
    ThermostatMode.off => Icons.power_settings_new,
  };
}
