import 'package:flutter/material.dart';

import '../../domain/entities/device.dart';

/// Libellés et icônes des modes de thermostat.
extension ThermostatModeLabels on ThermostatMode {
  String get label => switch (this) {
    ThermostatMode.auto => 'Auto',
    ThermostatMode.eco => 'Éco',
    ThermostatMode.comfort => 'Confort',
    ThermostatMode.manual => 'Manuel',
  };

  IconData get icon => switch (this) {
    ThermostatMode.auto => Icons.auto_mode,
    ThermostatMode.eco => Icons.eco_outlined,
    ThermostatMode.comfort => Icons.local_fire_department_outlined,
    ThermostatMode.manual => Icons.tune,
  };
}
