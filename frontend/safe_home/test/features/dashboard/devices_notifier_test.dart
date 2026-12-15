import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/core/error/failures.dart';
import 'package:safe_home/core/feedback/app_messenger.dart';
import 'package:safe_home/core/realtime/realtime_event.dart';
import 'package:safe_home/core/realtime/realtime_providers.dart';
import 'package:safe_home/features/dashboard/domain/entities/device_command.dart';
import 'package:safe_home/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:safe_home/features/dashboard/presentation/providers/devices_notifier.dart';

import '../../helpers/feature_fakes.dart';

void main() {
  late FakeDeviceRepository repository;
  late ProviderContainer container;
  late StreamController<RealtimeEvent> realtime;

  setUp(() async {
    repository = FakeDeviceRepository();
    realtime = StreamController<RealtimeEvent>.broadcast();
    addTearDown(realtime.close);
    container = ProviderContainer(
      overrides: [
        deviceRepositoryProvider.overrideWithValue(repository),
        realtimeEventsProvider.overrideWith((ref) => realtime.stream),
      ],
    );
    addTearDown(container.dispose);
    container.listen(devicesNotifierProvider, (_, _) {});
    await container.read(devicesNotifierProvider.future);
  });

  test('commande confirmée : état mis à jour et envoyé complet', () async {
    final light = container.read(devicesNotifierProvider).value![2];

    await container
        .read(devicesNotifierProvider.notifier)
        .sendCommand(light, DeviceCommand.power(on: true));

    final updated = container.read(devicesNotifierProvider).value![2];
    expect(updated.isOn, isTrue);
    expect(repository.commands.single.state, {
      'state': 'ON',
      'brightness': 100,
    });
  });

  test('commande refusée : état restauré et erreur signalée', () async {
    repository.commandFailure = const NetworkFailure('Serveur injoignable.');
    final light = container.read(devicesNotifierProvider).value![2];

    final pending = container
        .read(devicesNotifierProvider.notifier)
        .sendCommand(light, DeviceCommand.power(on: true));
    // Mise à jour optimiste immédiate.
    expect(container.read(devicesNotifierProvider).value![2].isOn, isTrue);
    await pending;

    expect(container.read(devicesNotifierProvider).value![2].isOn, isFalse);
    final message = container.read(appMessengerProvider);
    expect(message?.isError, isTrue);
    expect(message?.text, 'Serveur injoignable.');
  });

  test('lecture serveur périmée juste après une commande : l\'interrupteur '
      'ne se décoche pas', () async {
    final notifier = container.read(devicesNotifierProvider.notifier);
    final light = container.read(devicesNotifierProvider).value![2];
    final before = repository.devices;

    await notifier.sendCommand(light, DeviceCommand.power(on: true));
    // Le serveur renvoie encore l'ancien état (écho MQTT en retard).
    repository.devices = before;
    await notifier.refresh(silent: true);

    expect(container.read(devicesNotifierProvider).value![2].isOn, isTrue);
  });

  test('message temps réel : les équipements sont rechargés', () async {
    final light = container.read(devicesNotifierProvider).value![2];
    // Changement fait ailleurs (maquette 3D, autre téléphone).
    repository.devices = [
      for (final d in repository.devices)
        d.id == light.id
            ? d.copyWith(state: const {'state': 'ON', 'brightness': 60})
            : d,
    ];

    realtime.add(
      const RealtimeEvent(RealtimeEventKind.deviceState, 'p/home/salon/light'),
    );
    await Future<void>.delayed(const Duration(milliseconds: 900));

    final updated = container.read(devicesNotifierProvider).value![2];
    expect(updated.isOn, isTrue);
    expect(updated.brightness, 60);
  });
}
