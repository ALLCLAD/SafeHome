import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/feedback/app_messenger.dart';
import '../../../../core/realtime/realtime_refresh.dart';
import '../../../../core/utils/polling.dart';
import '../../domain/entities/alert.dart';
import 'surveillance_providers.dart';

/// Alertes de la maison : rechargées à chaque évènement de capteur ou
/// d'alarme reçu en temps réel, et toutes les [refreshInterval] par sécurité.
class AlertsNotifier extends AsyncNotifier<List<Alert>> {
  static const Duration refreshInterval = Duration(seconds: 15);

  @override
  Future<List<Alert>> build() {
    pollWhileListened(ref, refreshInterval, () => refresh(silent: true));
    // Le backend crée l'alerte à réception du statut du capteur : petit délai.
    refreshOnRealtime(
      ref,
      when: (event) => event.affectsAlerts,
      refresh: () => refresh(silent: true),
      debounce: const Duration(milliseconds: 1200),
    );
    return ref.watch(getAlertsUseCaseProvider)();
  }

  Future<void> refresh({bool silent = false}) async {
    final result = await AsyncValue.guard(
      () => ref.read(getAlertsUseCaseProvider)(),
    );
    if (result.hasError && state.hasValue) {
      if (!silent) _reportError(result.error!);
      return;
    }
    state = result;
  }

  Future<void> resolve(Alert alert) async {
    try {
      final resolved = await ref.read(resolveAlertUseCaseProvider)(alert.id);
      final alerts = state.valueOrNull ?? const <Alert>[];
      state = AsyncData([
        for (final current in alerts)
          current.id == resolved.id ? resolved : current,
      ]);
      ref
          .read(appMessengerProvider.notifier)
          .info('Alerte marquée comme résolue.');
    } on Object catch (error) {
      _reportError(error);
    }
  }

  /// Résout toutes les alertes actives (capteurs remis au repos côté serveur).
  Future<void> resolveAll() async {
    try {
      final count = await ref.read(resolveAllAlertsUseCaseProvider)();
      await refresh(silent: true);
      ref
          .read(appMessengerProvider.notifier)
          .info(
            count <= 1
                ? 'Alerte marquée comme résolue.'
                : '$count alertes marquées comme résolues.',
          );
    } on Object catch (error) {
      _reportError(error);
    }
  }

  void _reportError(Object error) {
    ref
        .read(appMessengerProvider.notifier)
        .error(
          error is Failure
              ? error.message
              : 'Action impossible pour le moment.',
        );
  }
}

final alertsNotifierProvider =
    AsyncNotifierProvider<AlertsNotifier, List<Alert>>(AlertsNotifier.new);
