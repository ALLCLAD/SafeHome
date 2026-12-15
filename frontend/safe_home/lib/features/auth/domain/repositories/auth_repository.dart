import '../entities/user.dart';

/// Contrat d'authentification dont dépendent les use cases.
///
/// Les implémentations lèvent uniquement des `Failure` (`core/error`).
abstract interface class AuthRepository {
  /// Authentifie l'utilisateur et persiste sa session.
  /// Si [rememberMe] est `false`, la session ne survit pas au redémarrage.
  Future<User> login({
    required String email,
    required String password,
    required bool rememberMe,
  });

  /// Session locale encore valide, ou `null` (absente, expirée, non mémorisée).
  Future<User?> restoreSession();

  /// Supprime la session locale.
  Future<void> logout();
}
