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

/// Carte pleine largeur d'une porte commandable à distance : porte de
/// garage motorisée ou porte d'entrée.
///
/// L'action principale ouvre / ferme la porte (la fermeture la verrouille).
/// Avec [showLockToggle], une porte fermée peut aussi être verrouillée ou
/// déverrouillée sans l'ouvrir. [confirmOpen] demande confirmation avant
/// l'ouverture.
class DoorCard extends StatelessWidget {
  const DoorCard({
    super.key,
    required this.device,
    required this.onCommand,
    this.showLockToggle = false,
    this.confirmOpen,
  });

  final Device device;
  final ValueChanged<DeviceCommand> onCommand;
  final bool showLockToggle;
  final Future<bool> Function()? confirmOpen;

  Future<void> _toggleDoor(bool open) async {
    if (!open && confirmOpen != null && !await confirmOpen!()) return;
    onCommand(DeviceCommand.door(open: !open));
  }

  @override
  Widget build(BuildContext context) {
    final open = device.isOpen;
    final locked = device.isLocked;
    final (status, tone) = open
        ? ('Ouverte', StatusTone.warning)
        : locked
        ? ('Verrouillée', StatusTone.success)
        : ('Déverrouillée', StatusTone.warning);
    return SafeCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconTile(
                icon: device.icon,
                color: device.iconColor,
                background: device.iconBackground,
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
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _toggleDoor(open),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryContainer,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: AppTextStyles.labelLg,
                  ),
                  icon: Icon(
                    open ? Icons.door_front_door : Icons.meeting_room_outlined,
                  ),
                  label: Text(open ? 'Fermer la porte' : 'Ouvrir la porte'),
                ),
              ),
              if (showLockToggle && !open) ...[
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  onPressed: () =>
                      onCommand(DeviceCommand.lock(locked: !locked)),
                  tooltip: locked ? 'Déverrouiller' : 'Verrouiller',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainerLow,
                    foregroundColor: AppColors.primaryContainer,
                    padding: const EdgeInsets.all(14),
                  ),
                  icon: Icon(locked ? Icons.lock_open : Icons.lock_outline),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
