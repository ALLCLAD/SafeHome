import '../error/failures.dart';
import 'api_exception.dart';

/// Exécute un appel de datasource et convertit toute erreur technique en
/// [Failure] : les repositories ne laissent rien d'autre remonter.
Future<T> guardApiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on ApiException catch (error) {
    throw error.toFailure();
  } on Failure {
    rethrow;
  } on Object {
    throw const ServerFailure('Réponse du serveur inattendue.');
  }
}

extension ApiExceptionMapping on ApiException {
  Failure toFailure() {
    if (isNetworkError) return NetworkFailure(message);
    if (statusCode == 401 || statusCode == 403) {
      return UnauthorizedFailure(message);
    }
    return ServerFailure(message);
  }
}
