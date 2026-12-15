import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/device.dart';
import '../../domain/entities/device_command.dart';
import 'device_tile_layout.dart';
import 'device_visuals.dart';

/// Tuile demi-largeur d'une serrure.
class LockTile extends StatelessWidget {
  const LockTile({super.key, required this.device, required this.onCommand});

  final Device device;
  final ValueChanged<DeviceCommand> onCommand;

  @override
  Widget build(BuildContext context) {
    final locked = device.isLocked;
    return DeviceTileLayout(
      device: device,
      trailing: StatusBadge(
        label: locked ? 'Fermé' : 'Ouvert',
        tone: locked ? StatusTone.success : StatusTone.warning,
      ),
      footer: DeviceActionButton(
        label: locked ? 'Déverrouiller' : 'Verrouiller',
        onPressed: () => onCommand(DeviceCommand.lock(locked: !locked)),
      ),
    );
  }
}

/// Carte pleine largeur de la porte de garage motorisée.
class GarageDoorCard extends StatelessWidget {
  const GarageDoorCard({
    super.key,
    required this.device,
    required this.onCommand,
  });

  final Device device;
  final ValueChanged<DeviceCommand> onCommand;

  @override
  Widget build(BuildContext context) {
    final open = device.isOpen;
    final (status, tone) = open
        ? ('Ouverte', StatusTone.warning)
        : device.isLocked
        ? ('Fermée', StatusTone.info)
        : ('Déverrouillée', StatusTone.warning);
    return SafeCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconTile(
            icon: device.icon,
            color: device.iconColor,
            background: AppColors.surfaceContainer,
            size: 56,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      device.zone.label,
                      style: AppTextStyles.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    StatusBadge(label: status, tone: tone, showDot: false),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  device.name,
                  style: AppTextStyles.headlineLg.copyWith(
                    color: AppColors.onBackground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => onCommand(DeviceCommand.garageDoor(open: !open)),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryContainer,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              textStyle: AppTextStyles.labelLg,
            ),
            child: Text(open ? 'Fermer' : 'Ouvrir'),
          ),
        ],
      ),
    );
  }
}
