import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/feedback/app_messenger.dart';
import '../../../../core/realtime/realtime_refresh.dart';
import '../../../../core/utils/polling.dart';
import '../../domain/entities/device.dart';
import '../../domain/entities/device_command.dart';
import 'dashboard_providers.dart';

/// Liste des équipements, rafraîchie périodiquement (et à chaque évènement
/// temps réel). Les commandes sont appliquées de façon optimiste puis
/// confirmées (ou annulées) selon la réponse du serveur.
class DevicesNotifier extends AsyncNotifier<List<Device>> {
  /// Filet de sécurité : le temps réel (MQTT) déclenche les mises à jour.
  static const Duration refreshInterval = Duration(seconds: 20);

  /// Après une commande, l'état local fait foi pendant ce délai : un
  /// rafraîchissement lancé avant la commande, ou l'écho tardif d'une
  /// maquette 3D, ne doit pas « décocher » l'interrupteur.
  static const Duration settleDelay = Duration(seconds: 4);

  final Map<int, DateTime> _lastCommandAt = {};
  final Map<int, int> _commandSequence = {};

  @override
  Future<List<Device>> build() {
    pollWhileListened(ref, refreshInterval, () => refresh(silent: true));
    refreshOnRealtime(
      ref,
      when: (event) => event.affectsDevices,
      refresh: () => refresh(silent: true),
    );
    return ref.watch(getDevicesUseCaseProvider)();
  }

  /// Recharge la liste. En cas d'échec, les données déjà affichées sont
  /// conservées ; l'erreur n'est signalée que si [silent] est faux.
  Future<void> refresh({bool silent = false}) async {
    final startedAt = DateTime.now();
    final result = await AsyncValue.guard(
      () => ref.read(getDevicesUseCaseProvider)(),
    );
    if (result.hasError) {
      if (state.hasValue) {
        if (!silent) _reportError(result.error!);
        return;
      }
      state = result;
      return;
    }
    state = AsyncData(
      _mergeWithPendingCommands(result.requireValue, startedAt),
    );
  }

  /// Conserve la version locale des équipements commandés récemment.
  List<Device> _mergeWithPendingCommands(
    List<Device> fetched,
    DateTime fetchStartedAt,
  ) {
    final local = {
      for (final d in state.valueOrNull ?? const <Device>[]) d.id: d,
    };
    final now = DateTime.now();
    return [
      for (final device in fetched)
        if (_isSettling(device.id, fetchStartedAt, now) &&
            local[device.id] != null)
          local[device.id]!
        else
          device,
    ];
  }

  bool _isSettling(int deviceId, DateTime fetchStartedAt, DateTime now) {
    final commandAt = _lastCommandAt[deviceId];
    if (commandAt == null) return false;
    return commandAt.isAfter(fetchStartedAt) ||
        now.difference(commandAt) < settleDelay;
  }

  Future<void> sendCommand(Device device, DeviceCommand command) async {
    if (!state.hasValue) return;
    final sequence = (_commandSequence[device.id] ?? 0) + 1;
    _commandSequence[device.id] = sequence;
    _lastCommandAt[device.id] = DateTime.now();

    final previous = _current(device.id) ?? device;
    _replace(previous.copyWith(state: command.applyTo(previous)));
    try {
      final updated = await ref.read(sendDeviceCommandUseCaseProvider)(
        previous,
        command,
      );
      // Une commande plus récente sur le même équipement l'emporte.
      if (_commandSequence[device.id] == sequence) {
        _lastCommandAt[device.id] = DateTime.now();
        _replace(updated);
      }
    } on Object catch (error) {
      if (_commandSequence[device.id] == sequence) {
        _lastCommandAt.remove(device.id);
        _replace(previous);
      }
      _reportError(error);
    }
  }

  Device? _current(int id) {
    for (final device in state.valueOrNull ?? const <Device>[]) {
      if (device.id == id) return device;
    }
    return null;
  }

  void _replace(Device device) {
    final devices = state.valueOrNull;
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
