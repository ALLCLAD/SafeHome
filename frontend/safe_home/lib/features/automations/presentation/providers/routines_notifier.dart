import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/feedback/app_messenger.dart';
import '../../domain/entities/routine.dart';
import 'automations_providers.dart';

/// Règles d'automatisation : chargement, activation, création, suppression.
class RoutinesNotifier extends AsyncNotifier<List<Routine>> {
  @override
  Future<List<Routine>> build() => ref.watch(getRoutinesUseCaseProvider)();

  Future<void> refresh() async {
    final result = await AsyncValue.guard(
      () => ref.read(getRoutinesUseCaseProvider)(),
    );
    if (result.hasError && state.hasValue) {
      _reportError(result.error!);
      return;
    }
    state = result;
  }

  /// Bascule optimiste, annulée si le serveur refuse.
  Future<void> toggle(Routine routine) async {
    _replace(routine.copyWith(isActive: !routine.isActive));
    try {
      final updated = await ref.read(toggleRoutineUseCaseProvider)(routine.id);
      _replace(updated);
    } on Object catch (error) {
      _replace(routine);
      _reportError(error);
    }
  }

  /// Crée la routine ; renvoie `null` en cas de succès, sinon le message
  /// d'erreur à afficher dans le formulaire (qui reste ouvert).
  Future<String?> create(RoutineDraft draft) async {
    try {
      final created = await ref.read(createRoutineUseCaseProvider)(draft);
      state = AsyncData([...?state.valueOrNull, created]);
      ref
          .read(appMessengerProvider.notifier)
          .info('Routine « ${created.name} » créée.');
      return null;
    } on Failure catch (failure) {
      return failure.message;
    } on Object {
      return 'La routine n\'a pas pu être enregistrée.';
    }
  }

  Future<void> delete(Routine routine) async {
    final previous = state.valueOrNull;
    if (previous == null) return;
    state = AsyncData([
      for (final current in previous)
        if (current.id != routine.id) current,
    ]);
    try {
      await ref.read(deleteRoutineUseCaseProvider)(routine.id);
      ref
          .read(appMessengerProvider.notifier)
          .info('Routine « ${routine.name} » supprimée.');
    } on Object catch (error) {
      state = AsyncData(previous);
      _reportError(error);
    }
  }

  void _replace(Routine routine) {
    final routines = state.valueOrNull;
    if (routines == null) return;
    state = AsyncData([
      for (final current in routines)
        current.id == routine.id ? routine : current,
    ]);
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

final routinesNotifierProvider =
    AsyncNotifierProvider<RoutinesNotifier, List<Routine>>(
      RoutinesNotifier.new,
    );
