import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/feedback/app_messenger.dart';
import '../../../dashboard/presentation/providers/devices_notifier.dart';
import '../../domain/entities/preset_scenario.dart';
import 'automations_providers.dart';

/// Exécution des scénarios « 1 clic » ; l'état indique le scénario en cours.
class ScenarioRunnerNotifier extends Notifier<PresetScenario?> {
  @override
  PresetScenario? build() => null;

  Future<void> run(PresetScenario scenario) async {
    if (state != null) return;
    state = scenario;
    final messenger = ref.read(appMessengerProvider.notifier);
    try {
      final result = await ref.read(triggerScenarioUseCaseProvider)(scenario);
      final applied = result.actionsApplied.length;
      messenger.info(
        applied == 0
            ? result.message
            : '${result.message} ($applied action${applied > 1 ? 's' : ''})',
      );
      await ref.read(devicesNotifierProvider.notifier).refresh(silent: true);
    } on Failure catch (failure) {
      messenger.error(failure.message);
    } on Object {
      messenger.error('Le scénario n\'a pas pu être lancé.');
    } finally {
      if (ref.mounted) state = null;
    }
  }
}

final scenarioRunnerProvider =
    NotifierProvider<ScenarioRunnerNotifier, PresetScenario?>(
      ScenarioRunnerNotifier.new,
    );
