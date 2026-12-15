import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/feedback/app_messenger.dart';
import '../../../../core/utils/polling.dart';
import '../../domain/entities/device.dart';
import '../../domain/entities/device_command.dart';
import 'dashboard_providers.dart';

/// Liste des équipements, rafraîchie périodiquement tant qu'un écran
/// l'affiche. Les commandes sont appliquées de façon optimiste puis
/// confirmées (ou annulées) selon la réponse du serveur.
class DevicesNotifier extends AsyncNotifier<List<Device>> {
  static const Duration refreshInterval = Duration(seconds: 15);

  @override
  Future<List<Device>> build() {
    pollWhileListened(ref, refreshInterval, () => refresh(silent: true));
    return ref.watch(getDevicesUseCaseProvider)();
  }

  /// Recharge la liste. En cas d'échec, les données déjà affichées sont
  /// conservées ; l'erreur n'est signalée que si [silent] est faux.
  Future<void> refresh({bool silent = false}) async {
    final result = await AsyncValue.guard(
      () => ref.read(getDevicesUseCaseProvider)(),
    );
    if (!ref.mounted) return;
    if (result.hasError && state.hasValue) {
      if (!silent) _reportError(result.error!);
      return;
    }
    state = result;
  }

  Future<void> sendCommand(Device device, DeviceCommand command) async {
    if (!state.hasValue) return;
    _replace(device.copyWith(state: command.applyTo(device)));
    try {
      final updated = await ref.read(sendDeviceCommandUseCaseProvider)(
        device,
        command,
      );
      if (ref.mounted) _replace(updated);
    } on Object catch (error) {
      if (!ref.mounted) return;
      _replace(device);
      _reportError(error);
    }
  }

  void _replace(Device device) {
    final devices = state.value;
    if (devices == null) return;
    state = AsyncData([
      for (final current in devices) current.id == device.id ? device : current,
    ]);
  }

  void _reportError(Object error) {
    ref
        .read(appMessengerProvider.notifier)
        .error(
          error is Failure
              ? error.message
              : 'La commande n\'a pas pu être envoyée.',
        );
  }
}

final devicesNotifierProvider =
    AsyncNotifierProvider<DevicesNotifier, List<Device>>(DevicesNotifier.new);
