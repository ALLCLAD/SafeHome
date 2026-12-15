import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_response_parser.dart';
import '../../domain/entities/preset_scenario.dart';
import '../../domain/entities/routine.dart';
import '../models/routine_model.dart';

/// Accès HTTP à `/api/routines`. Lève des [ApiException].
abstract interface class AutomationRemoteDataSource {
  Future<List<Routine>> getRoutines();
  Future<Routine> createRoutine(RoutineDraft draft);
  Future<Routine> toggleRoutine(int routineId);
  Future<void> deleteRoutine(int routineId);
  Future<ScenarioResult> triggerScenario(PresetScenario scenario);
}

class AutomationRemoteDataSourceImpl implements AutomationRemoteDataSource {
  const AutomationRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<Routine>> getRoutines() async => parseApiList(
    await _request(() => _dio.get<dynamic>('/routines')),
    RoutineModel.fromJson,
  );

  @override
  Future<Routine> createRoutine(RoutineDraft draft) async => parseApiData(
    await _request(
      () => _dio.post<dynamic>(
        '/routines',
        data: RoutineModel.toRequestJson(draft),
      ),
    ),
    RoutineModel.fromJson,
  );

  @override
  Future<Routine> toggleRoutine(int routineId) async => parseApiData(
    await _request(() => _dio.patch<dynamic>('/routines/$routineId/toggle')),
    RoutineModel.fromJson,
  );

  @override
  Future<void> deleteRoutine(int routineId) async => ensureApiSuccess(
    await _request(() => _dio.delete<dynamic>('/routines/$routineId')),
  );

  @override
  Future<ScenarioResult> triggerScenario(PresetScenario scenario) async =>
      parseApiData(
        await _request(
          () => _dio.post<dynamic>('/routines/scenarios/${scenario.apiValue}'),
        ),
        RoutineModel.scenarioResultFromJson,
      );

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
