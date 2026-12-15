import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/session_events.dart';
import 'auth_providers.dart';
import 'auth_state.dart';

/// Source de vérité de l'authentification : restaure la session au
/// démarrage, orchestre connexion / déconnexion via les use cases et
/// réagit aux sessions expirées signalées par la couche réseau.
class AuthNotifier extends Notifier<AuthState> {
  static const String sessionExpiredMessage =
      'Votre session a expiré, veuillez vous reconnecter.';
  static const String unexpectedErrorMessage =
      'Une erreur inattendue est survenue.';

  @override
  AuthState build() {
    final subscription = ref
        .watch(sessionEventsProvider)
        .onUnauthorized
        .listen((_) => _onSessionExpired());
    ref.onDispose(subscription.cancel);

    unawaited(_restoreSession());
    return const AuthChecking();
  }

  Future<void> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    if (state is Authenticating) return;
    state = const Authenticating();
    try {
      final user = await ref.read(loginUseCaseProvider)(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      if (ref.mounted) state = Authenticated(user);
    } on Failure catch (failure) {
      if (ref.mounted) state = Unauthenticated(errorMessage: failure.message);
    } on Object {
      if (ref.mounted) {
        state = const Unauthenticated(errorMessage: unexpectedErrorMessage);
      }
    }
  }

  Future<void> logout() async {
    await ref.read(logoutUseCaseProvider)();
    if (ref.mounted) state = const Unauthenticated();
  }

  Future<void> _restoreSession() async {
    try {
      final user = await ref.read(restoreSessionUseCaseProvider)();
      if (!ref.mounted || state is! AuthChecking) return;
      state = user == null ? const Unauthenticated() : Authenticated(user);
    } on Object {
      if (ref.mounted && state is AuthChecking) {
        state = const Unauthenticated();
      }
    }
  }

  Future<void> _onSessionExpired() async {
    if (state is! Authenticated) return;
    await ref.read(logoutUseCaseProvider)();
    if (ref.mounted) {
      state = const Unauthenticated(errorMessage: sessionExpiredMessage);
    }
  }
}

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
