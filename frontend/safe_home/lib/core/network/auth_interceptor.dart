import 'package:dio/dio.dart';

import '../local_storage/secure_storage_service.dart';

/// Ajoute le JWT à chaque requête et signale toute réponse 401 obtenue
/// avec un jeton (session expirée ou révoquée) via [onUnauthorized].
///
/// La purge de la session reste la responsabilité de la feature `auth`.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required TokenStorage tokenStorage, this.onUnauthorized})
    : _tokenStorage = tokenStorage;

  final TokenStorage _tokenStorage;
  final void Function()? onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final hadToken = err.requestOptions.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 && hadToken) {
      onUnauthorized?.call();
    }
    handler.next(err);
  }
}
