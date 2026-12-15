import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/feedback/app_messenger.dart';
import '../../../../core/utils/polling.dart';
import '../../domain/entities/alert.dart';
import 'surveillance_providers.dart';

/// Journal d'activité (alertes), rafraîchi toutes les [refreshInterval]
/// tant qu'il est affiché.
class AlertsNotifier extends AsyncNotifier<List<Alert>> {
  static const Duration refreshInterval = Duration(seconds: 10);

  @override
  Future<List<Alert>> build() {
    pollWhileListened(ref, refreshInterval, () => refresh(silent: true));
    return ref.watch(getAlertsUseCaseProvider)();
  }

  Future<void> refresh({bool silent = false}) async {
    final result = await AsyncValue.guard(
      () => ref.read(getAlertsUseCaseProvider)(),
    );
    if (!ref.mounted) return;
    if (result.hasError && state.hasValue) {
      if (!silent) _reportError(result.error!);
      return;
    }
    state = result;
  }

  Future<void> resolve(Alert alert) async {
    try {
      final resolved = await ref.read(resolveAlertUseCaseProvider)(alert.id);
      if (!ref.mounted) return;
      final alerts = state.value ?? const <Alert>[];
      state = AsyncData([
        for (final current in alerts)
          current.id == resolved.id ? resolved : current,
      ]);
      ref
          .read(appMessengerProvider.notifier)
          .info('Alerte marquée comme résolue.');
    } on Object catch (error) {
      if (ref.mounted) _reportError(error);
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
