import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/core/error/failures.dart';
import 'package:safe_home/core/feedback/app_messenger.dart';
import 'package:safe_home/features/dashboard/domain/entities/device_command.dart';
import 'package:safe_home/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:safe_home/features/dashboard/presentation/providers/devices_notifier.dart';

import '../../helpers/feature_fakes.dart';

void main() {
  late FakeDeviceRepository repository;
  late ProviderContainer container;

  setUp(() async {
    repository = FakeDeviceRepository();
    container = ProviderContainer(
      overrides: [deviceRepositoryProvider.overrideWithValue(repository)],
      retry: (_, _) => null,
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
}
