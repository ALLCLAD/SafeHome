import 'package:dio/dio.dart';

/// Erreur réseau normalisée, propre à la couche `data` (convertie en
/// `Failure` par les repositories avant de remonter au domaine).
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });

  /// Convertit une [DioException] en message lisible, en privilégiant le
  /// champ `message` renvoyé par le backend (`ApiError` / `ApiResponse`).
  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;
    final serverMessage = data is Map<String, dynamic>
        ? data['message'] as String?
        : null;

    if (serverMessage != null && serverMessage.isNotEmpty) {
      return ApiException(serverMessage, statusCode: statusCode);
    }

    final message = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'Le serveur met trop de temps à répondre.',
      DioExceptionType.connectionError =>
        'Impossible de joindre le serveur SafeHome.',
      DioExceptionType.cancel => 'Requête annulée.',
      _ => switch (statusCode) {
        401 => 'Session expirée ou identifiants invalides.',
        403 => 'Accès refusé.',
        404 => 'Ressource introuvable.',
        final int code when code >= 500 => 'Le serveur a rencontré une erreur.',
        _ => 'Une erreur inattendue est survenue.',
      },
    };
    return ApiException(
      message,
      statusCode: statusCode,
      isNetworkError: response == null,
    );
  }

  final String message;
  final int? statusCode;

  /// `true` si aucune réponse n'a été reçue (pas de réseau, délai dépassé).
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
