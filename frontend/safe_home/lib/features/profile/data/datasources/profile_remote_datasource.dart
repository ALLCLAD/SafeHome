import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_response_parser.dart';
import '../../domain/entities/audit_entry.dart';
import '../../domain/entities/system_status.dart';
import '../models/audit_entry_model.dart';

/// Accès HTTP à `/api/health` et `/api/audit`. Lève des [ApiException].
abstract interface class ProfileRemoteDataSource {
  Future<SystemStatus> getSystemStatus();
  Future<List<AuditEntry>> getAuditLog();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  const ProfileRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<SystemStatus> getSystemStatus() async {
    final stopwatch = Stopwatch()..start();
    try {
      // `/health` ne passe pas par l'enveloppe `ApiResponse`.
      final response = await _dio.get<dynamic>('/health');
      stopwatch.stop();
      final body = response.data;
      final map = body is Map<String, dynamic>
          ? body
          : const <String, dynamic>{};
      return SystemStatus(
        isOnline: map['status'] == 'UP',
        latency: stopwatch.elapsed,
        isSecureTransport: _dio.options.baseUrl.startsWith('https://'),
        mqttTopicPrefix: map['mqttTopicPrefix'] as String?,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<List<AuditEntry>> getAuditLog() async {
    try {
      final response = await _dio.get<dynamic>('/audit');
      return parseApiList(response, AuditEntryModel.fromJson);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
