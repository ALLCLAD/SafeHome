import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../local_storage/secure_storage_service.dart';
import 'auth_interceptor.dart';
import 'session_events.dart';

/// Fabrique de l'instance [Dio] partagée par toutes les datasources.
abstract final class DioClient {
  static Dio create({
    required String baseUrl,
    required TokenStorage tokenStorage,
    void Function()? onUnauthorized,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
      ),
    );

    dio.interceptors.add(
      AuthInterceptor(
        tokenStorage: tokenStorage,
        onUnauthorized: onUnauthorized,
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(
        // Ni en-têtes ni corps : évite de journaliser JWT et mots de passe.
        LogInterceptor(
          requestHeader: false,
          responseHeader: false,
          requestBody: false,
          responseBody: false,
          logPrint: (line) => debugPrint(line.toString()),
        ),
      );
    }
    return dio;
  }
}

final dioProvider = Provider<Dio>((ref) {
  final dio = DioClient.create(
    baseUrl: AppConfig.apiBaseUrl,
    tokenStorage: ref.watch(tokenStorageProvider),
    onUnauthorized: ref.watch(sessionEventsProvider).notifyUnauthorized,
  );
  ref.onDispose(dio.close);
  return dio;
});
