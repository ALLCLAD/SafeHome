import 'package:flutter/material.dart';

import '../../domain/entities/device.dart';
import '../../domain/entities/device_command.dart';
import 'climate_device_tiles.dart';
import 'light_device_cards.dart';
import 'lock_device_cards.dart';

/// Disposition des équipements fidèle à la maquette : premier éclairage
/// en carte pleine largeur, tuiles en deux colonnes, porte de garage en
/// carte pleine largeur à la fin. La porte d'entrée, en accès rapide en
/// haut de l'accueil, n'est pas répétée ici.
class DeviceGrid extends StatelessWidget {
  const DeviceGrid({
    super.key,
    required this.devices,
    required this.onCommand,
    required this.onOpenThermostat,
  });

  static const double spacing = 16;

  final List<Device> devices;
  final void Function(Device device, DeviceCommand command) onCommand;
  final ValueChanged<Device> onOpenThermostat;

  @override
  Widget build(BuildContext context) {
    final lights = devices.where((d) => d.type == DeviceType.light).toList();
    final featured = lights.isEmpty ? null : lights.first;
    final garageDoors = devices.where((d) => d.isGarageDoor).toList();
    final tiles = [
      for (final device in devices)
        if (device != featured &&
            !device.isGarageDoor &&
            !device.isEntranceDoor)
          device,
    ];

    return Column(
      children: [
        if (featured != null) ...[
          FeaturedLightCard(
            device: featured,
            onCommand: (command) => onCommand(featured, command),
          ),
          const SizedBox(height: spacing),
        ],
        for (var i = 0; i < tiles.length; i += 2) ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildTile(tiles[i])),
                const SizedBox(width: spacing),
                Expanded(
                  child: i + 1 < tiles.length
                      ? _buildTile(tiles[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          const SizedBox(height: spacing),
        ],
        for (final door in garageDoors) ...[
          DoorCard(
            device: door,
            onCommand: (command) => onCommand(door, command),
          ),
          const SizedBox(height: spacing),
        ],
      ],
    );
  }

  Widget _buildTile(Device device) {
    void send(DeviceCommand command) => onCommand(device, command);
    return switch (device.type) {
      DeviceType.light => LightTile(device: device, onCommand: send),
      DeviceType.lock => LockTile(device: device, onCommand: send),
      DeviceType.shutter => ShutterTile(device: device, onCommand: send),
      DeviceType.thermostat => ThermostatTile(
        device: device,
        onOpen: () => onOpenThermostat(device),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
