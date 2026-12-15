import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/device.dart';
import '../../domain/entities/device_command.dart';
import 'device_tile_layout.dart';
import 'thermostat_labels.dart';

/// Tuile demi-largeur d'un thermostat, ouvre l'écran de réglage détaillé.
class ThermostatTile extends StatelessWidget {
  const ThermostatTile({super.key, required this.device, required this.onOpen});

  final Device device;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final current = device.currentTemperature ?? device.targetTemperature;
    return DeviceTileLayout(
      device: device,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          '${current.toStringAsFixed(1)}°C',
          style: AppTextStyles.labelLg.copyWith(color: AppColors.onBackground),
        ),
      ),
      footer: DeviceActionButton(
        label: 'Mode ${device.thermostatMode.label}',
        icon: Icons.chevron_right,
        onPressed: onOpen,
      ),
    );
  }
}

/// Tuile demi-largeur d'un volet roulant : ouverture / fermeture complètes.
class ShutterTile extends StatelessWidget {
  const ShutterTile({super.key, required this.device, required this.onCommand});

  final Device device;
  final ValueChanged<DeviceCommand> onCommand;

  @override
  Widget build(BuildContext context) {
    return DeviceTileLayout(
      device: device,
      trailing: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          '${device.shutterClosedPercent}% fermé',
          textAlign: TextAlign.end,
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.onBackground),
        ),
      ),
      footer: Row(
        children: [
          Expanded(
            child: DeviceActionButton(
              icon: Icons.arrow_upward,
              tooltip: 'Ouvrir le volet',
              onPressed: device.shutterPosition == 100
                  ? null
                  : () => onCommand(DeviceCommand.shutter(100)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DeviceActionButton(
              icon: Icons.arrow_downward,
              tooltip: 'Fermer le volet',
              onPressed: device.shutterPosition == 0
                  ? null
                  : () => onCommand(DeviceCommand.shutter(0)),
            ),
          ),
        ],
      ),
    );
  }
}
