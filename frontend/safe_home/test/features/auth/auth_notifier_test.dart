import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/core/error/failures.dart';
import 'package:safe_home/core/network/session_events.dart';
import 'package:safe_home/features/auth/presentation/providers/auth_notifier.dart';
import 'package:safe_home/features/auth/presentation/providers/auth_providers.dart';
import 'package:safe_home/features/auth/presentation/providers/auth_state.dart';

import '../../helpers/auth_fakes.dart';

void main() {
  late FakeAuthRepository repository;

  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Instancie le notifier et laisse la restauration de session aboutir.
  Future<ProviderContainer> startedContainer() async {
    final container = createContainer();
    container.listen(authNotifierProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    return container;
  }

  setUp(() => repository = FakeAuthRepository());

  test('démarre en vérification de session', () {
    final container = createContainer();
    expect(container.read(authNotifierProvider), isA<AuthChecking>());
  });

  test('sans session → Unauthenticated sans erreur', () async {
    final container = await startedContainer();
    final state = container.read(authNotifierProvider);
    expect(state, isA<Unauthenticated>());
    expect((state as Unauthenticated).errorMessage, isNull);
  });

  test('session restaurée → Authenticated', () async {
    repository.restoredUser = testUser;
    final container = await startedContainer();
    final state = container.read(authNotifierProvider);
    expect(state, isA<Authenticated>());
    expect((state as Authenticated).user, testUser);
  });

  test('login réussi : Authenticating puis Authenticated', () async {
    final container = await startedContainer();
    final states = <AuthState>[];
    container.listen(authNotifierProvider, (_, next) => states.add(next));

    await container
        .read(authNotifierProvider.notifier)
        .login(email: ' alex@safehome.fr ', password: 'pw', rememberMe: false);

    expect(states.first, isA<Authenticating>());
    expect(states.last, isA<Authenticated>());
    expect(repository.lastLogin?.email, 'alex@safehome.fr');
    expect(repository.lastLogin?.rememberMe, isFalse);
  });

  test('login refusé → Unauthenticated avec le message de l\'échec', () async {
    repository.loginFailure = const UnauthorizedFailure(
      'Email ou mot de passe incorrect.',
    );
    final container = await startedContainer();

    await container
        .read(authNotifierProvider.notifier)
        .login(email: 'a@b.fr', password: 'x', rememberMe: true);

    final state = container.read(authNotifierProvider) as Unauthenticated;
    expect(state.errorMessage, 'Email ou mot de passe incorrect.');
  });

  test('logout → Unauthenticated et session purgée', () async {
    repository.restoredUser = testUser;
    final container = await startedContainer();

    await container.read(authNotifierProvider.notifier).logout();

    expect(container.read(authNotifierProvider), isA<Unauthenticated>());
    expect(repository.logoutCalls, 1);
  });

  test('401 signalé par le réseau → déconnexion « session expirée »', () async {
    repository.restoredUser = testUser;
    final container = await startedContainer();

    container.read(sessionEventsProvider).notifyUnauthorized();
    await Future<void>.delayed(Duration.zero);

    final state = container.read(authNotifierProvider) as Unauthenticated;
    expect(state.errorMessage, AuthNotifier.sessionExpiredMessage);
    expect(repository.logoutCalls, 1);
  });
}
