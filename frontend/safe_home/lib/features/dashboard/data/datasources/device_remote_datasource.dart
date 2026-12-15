import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_response_parser.dart';
import '../../domain/entities/device.dart';
import '../models/device_model.dart';

/// Accès HTTP à `/api/devices`. Lève des [ApiException].
abstract interface class DeviceRemoteDataSource {
  Future<List<Device>> getDevices();
  Future<Device> sendCommand(int deviceId, Map<String, Object?> state);
}

class DeviceRemoteDataSourceImpl implements DeviceRemoteDataSource {
  const DeviceRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<Device>> getDevices() async {
    try {
      final response = await _dio.get<dynamic>('/devices');
      final devices = parseApiList<Device?>(response, DeviceModel.fromJson);
      return devices.whereType<Device>().toList();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  @override
  Future<Device> sendCommand(int deviceId, Map<String, Object?> state) async {
    try {
      final response = await _dio.post<dynamic>(
        '/devices/$deviceId/command',
        data: {'command': DeviceModel.encodeState(state)},
      );
      final device = parseApiData<Device?>(response, DeviceModel.fromJson);
      if (device == null) {
        throw const ApiException('Équipement non pris en charge.');
      }
      return device;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
