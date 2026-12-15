import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/device.dart';

/// Icône et teinte associées à chaque type d'équipement.
extension DeviceVisuals on Device {
  IconData get icon => switch (type) {
    DeviceType.light => Icons.lightbulb_outline,
    DeviceType.lock =>
      isGarageDoor
          ? Icons.garage_outlined
          : isEntranceDoor
          ? Icons.door_front_door_outlined
          : Icons.lock_outline,
    DeviceType.shutter => Icons.blinds_closed,
    DeviceType.thermostat => Icons.thermostat,
    DeviceType.smokeSensor => Icons.local_fire_department_outlined,
    DeviceType.waterLeakSensor => Icons.water_drop_outlined,
    DeviceType.motionSensor => Icons.sensors,
  };

  /// Couleur de fond de la tuile d'icône selon l'état.
  Color get iconBackground {
    if (type == DeviceType.lock && isLocked) return AppColors.successSurface;
    if (type == DeviceType.light && isOn) return const Color(0xFFE0F2FE);
    return AppColors.surfaceContainer;
  }

  Color get iconColor {
    if (type == DeviceType.lock && isLocked) return AppColors.onSuccessSurface;
    if (type == DeviceType.light && isOn) return AppColors.secondary;
    return AppColors.primaryContainer;
  }
}
