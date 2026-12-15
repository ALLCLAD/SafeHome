import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stockage clé/valeur chiffré générique (données de session, préférences).
abstract interface class SecureStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Contrat de persistance du jeton JWT (lu par l'intercepteur réseau).
abstract interface class TokenStorage {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<void> deleteToken();
}

/// Implémentation chiffrée (Keystore Android / Keychain iOS) des deux contrats.
class SecureStorageService implements SecureStorage, TokenStorage {
  const SecureStorageService(this._storage);

  static const String _tokenKey = 'safehome_jwt';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<String?> readToken() => read(_tokenKey);

  @override
  Future<void> writeToken(String token) => write(_tokenKey, token);

  @override
  Future<void> deleteToken() => delete(_tokenKey);
}

final secureStorageServiceProvider = Provider<SecureStorageService>(
  (ref) => const SecureStorageService(FlutterSecureStorage()),
);

final secureStorageProvider = Provider<SecureStorage>(
  (ref) => ref.watch(secureStorageServiceProvider),
);

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => ref.watch(secureStorageServiceProvider),
);
