/// Échecs métier exposés par les repositories au domaine et à la présentation.
/// Aucune dépendance réseau (Dio) ne remonte au-delà de la couche `data`.
sealed class Failure implements Exception {
  const Failure(this.message);

  /// Message prêt à être affiché à l'utilisateur.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Serveur injoignable, délai dépassé, pas de réseau.
final class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Identifiants refusés ou session expirée.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

/// Erreur renvoyée par le serveur ou réponse inexploitable.
final class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// Données saisies invalides (refusées avant tout appel réseau).
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
