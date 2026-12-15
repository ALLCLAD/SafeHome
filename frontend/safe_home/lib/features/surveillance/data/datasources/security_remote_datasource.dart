import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_response_parser.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/incident_type.dart';
import '../models/alert_model.dart';

/// Accès HTTP à `/api/alerts`. Lève des [ApiException].
abstract interface class SecurityRemoteDataSource {
  Future<List<Alert>> getAlerts();
  Future<Alert> resolveAlert(int alertId);
  Future<int> resolveAllAlerts();
  Future<Alert> triggerEmergency();
  Future<Alert> simulateIncident(IncidentType incident);
}

class SecurityRemoteDataSourceImpl implements SecurityRemoteDataSource {
  const SecurityRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<Alert>> getAlerts() async {
    final response = await _request(() => _dio.get<dynamic>('/alerts'));
    return parseApiList(response, AlertModel.fromJson);
  }

  @override
  Future<Alert> resolveAlert(int alertId) =>
      _single(() => _dio.put<dynamic>('/alerts/$alertId/resolve'));

  @override
  Future<int> resolveAllAlerts() async {
    final response = await _request(
      () => _dio.put<dynamic>('/alerts/resolve-all'),
    );
    ensureApiSuccess(response);
    final data = (response.data as Map)['data'];
    return data is num ? data.toInt() : 0;
  }

  @override
  Future<Alert> triggerEmergency() =>
      _single(() => _dio.post<dynamic>('/alerts/emergency'));

  @override
  Future<Alert> simulateIncident(IncidentType incident) => _single(
    () => _dio.post<dynamic>(
      '/alerts/simulate',
      data: {
        'zone': incident.zone.apiValue,
        'severity': incident.severity.apiValue,
        'message': incident.message,
      },
    ),
  );

  Future<Alert> _single(Future<Response<dynamic>> Function() call) async =>
      parseApiData(await _request(call), AlertModel.fromJson);

  Future<Response<dynamic>> _request(
    Future<Response<dynamic>> Function() call,
  ) async {
    try {
      return await call();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
