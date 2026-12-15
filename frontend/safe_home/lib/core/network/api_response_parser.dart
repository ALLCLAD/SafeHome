import 'package:dio/dio.dart';

import 'api_exception.dart';

/// Extrait le champ `data` de l'enveloppe `ApiResponse<T>` du backend
/// et le convertit avec [fromJson].
T parseApiData<T>(
  Response<dynamic> response,
  T Function(Map<String, dynamic> json) fromJson,
) {
  final body = response.data;
  if (body is! Map<String, dynamic>) {
    throw const ApiException('Réponse du serveur invalide.');
  }
  final data = body['data'];
  if (data is! Map<String, dynamic>) {
    throw ApiException(
      (body['message'] as String?) ?? 'Réponse du serveur incomplète.',
      statusCode: response.statusCode,
    );
  }
  try {
    return fromJson(data);
  } on Object {
    throw const ApiException('Réponse du serveur illisible.');
  }
}

/// Variante de [parseApiData] pour un `data` de type liste.
List<T> parseApiList<T>(
  Response<dynamic> response,
  T Function(Map<String, dynamic> json) fromJson,
) {
  final body = response.data;
  if (body is! Map<String, dynamic>) {
    throw const ApiException('Réponse du serveur invalide.');
  }
  final data = body['data'];
  if (data is! List) {
    throw ApiException(
      (body['message'] as String?) ?? 'Réponse du serveur incomplète.',
      statusCode: response.statusCode,
    );
  }
  try {
    return [for (final item in data) fromJson(item as Map<String, dynamic>)];
  } on Object {
    throw const ApiException('Réponse du serveur illisible.');
  }
}

/// Pour les endpoints qui ne renvoient qu'un message (`data` nul).
void ensureApiSuccess(Response<dynamic> response) {
  final body = response.data;
  if (body is Map<String, dynamic> && body['success'] == false) {
    throw ApiException(
      (body['message'] as String?) ?? 'Opération refusée par le serveur.',
      statusCode: response.statusCode,
    );
  }
}
