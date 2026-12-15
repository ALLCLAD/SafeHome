import 'dart:convert';

import 'package:safe_home/core/error/failures.dart';
import 'package:safe_home/core/local_storage/secure_storage_service.dart';
import 'package:safe_home/features/auth/domain/entities/user.dart';
import 'package:safe_home/features/auth/domain/repositories/auth_repository.dart';

const testUser = User(
  id: 1,
  email: 'alex.dupont@safehome.fr',
  fullName: 'Alex Dupont',
  role: 'ROLE_USER',
);

/// JWT non signé portant uniquement un claim `exp`.
String fakeJwt({required DateTime expiresAt}) {
  String encode(Map<String, dynamic> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final exp = expiresAt.millisecondsSinceEpoch ~/ 1000;
  return '${encode({'alg': 'HS256'})}.${encode({'exp': exp})}.signature';
}

/// Repository en mémoire, configurable pour chaque scénario.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.restoredUser, this.loginFailure});

  User? restoredUser;
  Failure? loginFailure;
  int logoutCalls = 0;
  ({String email, String password, bool rememberMe})? lastLogin;

  @override
  Future<User> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    lastLogin = (email: email, password: password, rememberMe: rememberMe);
    final failure = loginFailure;
    if (failure != null) throw failure;
    return testUser;
  }

  @override
  Future<User?> restoreSession() async => restoredUser;

  @override
  Future<void> logout() async => logoutCalls++;
}

/// Stockage sécurisé en mémoire (remplace flutter_secure_storage en test).
class InMemorySecureStorage implements SecureStorage, TokenStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> readToken() => read('token');

  @override
  Future<void> writeToken(String token) => write('token', token);

  @override
  Future<void> deleteToken() => delete('token');
}
