import '../../domain/entities/user.dart';

/// États d'authentification observés par l'UI et par le routeur.
sealed class AuthState {
  const AuthState();
}

/// Démarrage : lecture de la session locale en cours.
final class AuthChecking extends AuthState {
  const AuthChecking();
}

/// Aucun utilisateur connecté. [errorMessage] décrit le dernier échec
/// (identifiants refusés, réseau, session expirée) à afficher une fois.
final class Unauthenticated extends AuthState {
  const Unauthenticated({this.errorMessage});

  final String? errorMessage;
}

/// Requête de connexion en cours.
final class Authenticating extends AuthState {
  const Authenticating();
}

final class Authenticated extends AuthState {
  const Authenticated(this.user);

  final User user;
}
