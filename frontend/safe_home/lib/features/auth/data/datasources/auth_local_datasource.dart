import 'dart:convert';

import '../../../../core/local_storage/secure_storage_service.dart';
import '../models/auth_session_model.dart';
import '../models/user_model.dart';

/// Session lue depuis le stockage sécurisé.
typedef CachedSession = ({AuthSessionModel session, bool rememberMe});

/// Persistance locale chiffrée de la session (jeton + profil + préférence).
abstract interface class AuthLocalDataSource {
  Future<void> saveSession(
    AuthSessionModel session, {
    required bool rememberMe,
  });
  Future<CachedSession?> readSession();
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl({
    required TokenStorage tokenStorage,
    required SecureStorage storage,
  }) : _tokenStorage = tokenStorage,
       _storage = storage;

  static const String _userKey = 'safehome_user';
  static const String _rememberMeKey = 'safehome_remember_me';

  final TokenStorage _tokenStorage;
  final SecureStorage _storage;

  @override
  Future<void> saveSession(
    AuthSessionModel session, {
    required bool rememberMe,
  }) async {
    await _tokenStorage.writeToken(session.token);
    await _storage.write(_userKey, jsonEncode(session.user.toJson()));
    await _storage.write(_rememberMeKey, rememberMe.toString());
  }

  @override
  Future<CachedSession?> readSession() async {
    final token = await _tokenStorage.readToken();
    final rawUser = await _storage.read(_userKey);
    if (token == null || token.isEmpty || rawUser == null) return null;

    final user = UserModel.fromJson(
      jsonDecode(rawUser) as Map<String, dynamic>,
    );
    final rememberMe = await _storage.read(_rememberMeKey) == 'true';
    return (
      session: AuthSessionModel(token: token, user: user),
      rememberMe: rememberMe,
    );
  }

  @override
  Future<void> clearSession() async {
    await _tokenStorage.deleteToken();
    await _storage.delete(_userKey);
    await _storage.delete(_rememberMeKey);
  }
}
