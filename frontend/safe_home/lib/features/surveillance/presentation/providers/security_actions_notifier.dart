import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/feedback/app_messenger.dart';
import '../../../dashboard/presentation/providers/devices_notifier.dart';
import '../../domain/entities/incident_type.dart';
import 'alerts_notifier.dart';
import 'surveillance_providers.dart';

/// Action de sécurité en cours d'exécution (pour les indicateurs de
/// chargement) : verrouillage d'urgence ou simulation d'incident.
sealed class SecurityAction {
  const SecurityAction();
}

final class EmergencyLockdownAction extends SecurityAction {
  const EmergencyLockdownAction();
}

final class SimulationAction extends SecurityAction {
  const SimulationAction(this.incident);

  final IncidentType incident;
}

/// Orchestre les actions de sécurité ponctuelles puis rafraîchit les
/// données impactées (alertes, état des serrures).
class SecurityActionsNotifier extends Notifier<SecurityAction?> {
  @override
  SecurityAction? build() => null;

  Future<void> triggerEmergencyLockdown() => _run(
    const EmergencyLockdownAction(),
    () => ref.read(triggerEmergencyLockdownUseCaseProvider)(),
    success:
        'Verrouillage d\'urgence activé : toutes les serrures sont fermées.',
  );

  Future<void> simulateIncident(IncidentType incident) => _run(
    SimulationAction(incident),
    () => ref.read(simulateIncidentUseCaseProvider)(incident),
    success: 'Incident simulé : ${incident.message}.',
  );

  Future<void> _run(
    SecurityAction action,
    Future<Object?> Function() operation, {
    required String success,
  }) async {
    if (state != null) return;
    state = action;
    final messenger = ref.read(appMessengerProvider.notifier);
    try {
      await operation();
      messenger.info(success);
      await Future.wait([
        ref.read(alertsNotifierProvider.notifier).refresh(silent: true),
        ref.read(devicesNotifierProvider.notifier).refresh(silent: true),
      ]);
    } on Failure catch (failure) {
      messenger.error(failure.message);
    } on Object {
      messenger.error('Action impossible pour le moment.');
    } finally {
      if (ref.mounted) state = null;
    }
  }
}

final securityActionsProvider =
    NotifierProvider<SecurityActionsNotifier, SecurityAction?>(
      SecurityActionsNotifier.new,
    );
