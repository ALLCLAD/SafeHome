import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/core/error/failures.dart';
import 'package:safe_home/core/network/api_exception.dart';
import 'package:safe_home/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:safe_home/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:safe_home/features/auth/data/models/auth_session_model.dart';
import 'package:safe_home/features/auth/data/models/user_model.dart';
import 'package:safe_home/features/auth/data/repositories_impl/auth_repository_impl.dart';

import '../../helpers/auth_fakes.dart';

class _FakeRemote implements AuthRemoteDataSource {
  _FakeRemote({this.session, this.error});

  final AuthSessionModel? session;
  final ApiException? error;

  @override
  Future<AuthSessionModel> login({
    required String email,
    required String password,
  }) async {
    if (error != null) throw error!;
    return session!;
  }
}

void main() {
  final now = DateTime.utc(2026, 12, 15, 12);
  const user = UserModel(
    id: 1,
    email: 'alex.dupont@safehome.fr',
    fullName: 'Alex Dupont',
    role: 'ROLE_USER',
  );
  final validToken = fakeJwt(expiresAt: now.add(const Duration(hours: 2)));

  late InMemorySecureStorage storage;
  late AuthLocalDataSource local;

  setUp(() {
    storage = InMemorySecureStorage();
    local = AuthLocalDataSourceImpl(tokenStorage: storage, storage: storage);
  });

  AuthRepositoryImpl repository({AuthRemoteDataSource? remote}) =>
      AuthRepositoryImpl(
        remote:
            remote ??
            _FakeRemote(
              session: AuthSessionModel(token: validToken, user: user),
            ),
        local: local,
        clock: () => now,
      );

  group('login', () {
    test('persiste la session et renvoie l\'utilisateur', () async {
      final result = await repository().login(
        email: user.email,
        password: 'secret',
        rememberMe: true,
      );

      expect(result, user);
      expect(await storage.readToken(), validToken);
      final cached = await local.readSession();
      expect(cached?.session.user, user);
      expect(cached?.rememberMe, isTrue);
    });

    test('401 → UnauthorizedFailure « identifiants incorrects »', () async {
      final repo = repository(
        remote: _FakeRemote(
          error: const ApiException(
            'Authentification requise',
            statusCode: 401,
          ),
        ),
      );

      await expectLater(
        repo.login(email: 'a@b.fr', password: 'x', rememberMe: true),
        throwsA(
          isA<UnauthorizedFailure>().having(
            (f) => f.message,
            'message',
            AuthRepositoryImpl.invalidCredentialsMessage,
          ),
        ),
      );
      expect(await storage.readToken(), isNull);
    });

    test('serveur injoignable → NetworkFailure', () {
      final repo = repository(
        remote: _FakeRemote(
          error: const ApiException('Injoignable', isNetworkError: true),
        ),
      );
      expect(
        repo.login(email: 'a@b.fr', password: 'x', rememberMe: true),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('erreur serveur → ServerFailure avec le message du backend', () {
      final repo = repository(
        remote: _FakeRemote(
          error: const ApiException('Corps JSON invalide', statusCode: 400),
        ),
      );
      expect(
        repo.login(email: 'a@b.fr', password: 'x', rememberMe: true),
        throwsA(
          isA<ServerFailure>().having(
            (f) => f.message,
            'message',
            'Corps JSON invalide',
          ),
        ),
      );
    });
  });

  group('restoreSession', () {
    test('aucune session → null', () async {
      expect(await repository().restoreSession(), isNull);
    });

    test('session mémorisée et valide → utilisateur', () async {
      await local.saveSession(
        AuthSessionModel(token: validToken, user: user),
        rememberMe: true,
      );
      expect(await repository().restoreSession(), user);
    });

    test('« Se souvenir de moi » décoché → session purgée', () async {
      await local.saveSession(
        AuthSessionModel(token: validToken, user: user),
        rememberMe: false,
      );
      expect(await repository().restoreSession(), isNull);
      expect(storage.values, isEmpty);
    });

    test('jeton expiré → session purgée', () async {
      await local.saveSession(
        AuthSessionModel(
          token: fakeJwt(expiresAt: now.subtract(const Duration(hours: 1))),
          user: user,
        ),
        rememberMe: true,
      );
      expect(await repository().restoreSession(), isNull);
      expect(storage.values, isEmpty);
    });

    test('données corrompues → session purgée', () async {
      await storage.writeToken(validToken);
      await storage.write('safehome_user', '{corrompu');
      expect(await repository().restoreSession(), isNull);
      expect(storage.values, isEmpty);
    });
  });

  test('logout purge la session', () async {
    await local.saveSession(
      AuthSessionModel(token: validToken, user: user),
      rememberMe: true,
    );
    await repository().logout();
    expect(storage.values, isEmpty);
  });
}
