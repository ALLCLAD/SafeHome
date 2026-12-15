import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/device.dart';
import '../../domain/entities/home_summary.dart';
import 'devices_notifier.dart';
import 'zone_filter_notifier.dart';

/// Équipements commandables de la pièce sélectionnée.
final visibleActuatorsProvider = Provider<AsyncValue<List<Device>>>((ref) {
  final zone = ref.watch(zoneFilterProvider);
  return ref
      .watch(devicesNotifierProvider)
      .whenData(
        (devices) => [
          for (final device in devices)
            if (device.type.isActuator && (zone == null || device.zone == zone))
              device,
        ],
      );
});

/// Indicateurs de l'accueil, `null` tant que les équipements sont inconnus.
final homeSummaryProvider = Provider<HomeSummary?>((ref) {
  final devices = ref.watch(devicesNotifierProvider).valueOrNull;
  return devices == null ? null : HomeSummary.fromDevices(devices);
});

/// Équipement par identifiant (écrans de détail).
final deviceByIdProvider = Provider.family<Device?, int>((ref, id) {
  final devices = ref.watch(devicesNotifierProvider).valueOrNull ?? const [];
  for (final device in devices) {
    if (device.id == id) return device;
  }
  return null;
});

/// Porte d'entrée (accès rapide de l'accueil), `null` si absente.
final entranceDoorProvider = Provider<Device?>((ref) {
  final devices = ref.watch(devicesNotifierProvider).valueOrNull ?? const [];
  for (final device in devices) {
    if (device.isEntranceDoor) return device;
  }
  return null;
});
