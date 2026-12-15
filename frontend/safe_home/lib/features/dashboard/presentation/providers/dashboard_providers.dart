import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/device_remote_datasource.dart';
import '../../data/repositories_impl/device_repository_impl.dart';
import '../../domain/repositories/device_repository.dart';
import '../../domain/usecases/get_devices_usecase.dart';
import '../../domain/usecases/send_device_command_usecase.dart';

// Câblage des dépendances de la feature `dashboard` (équipements).

final deviceRemoteDataSourceProvider = Provider<DeviceRemoteDataSource>(
  (ref) => DeviceRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final deviceRepositoryProvider = Provider<DeviceRepository>(
  (ref) => DeviceRepositoryImpl(ref.watch(deviceRemoteDataSourceProvider)),
);

final getDevicesUseCaseProvider = Provider<GetDevicesUseCase>(
  (ref) => GetDevicesUseCase(ref.watch(deviceRepositoryProvider)),
);

final sendDeviceCommandUseCaseProvider = Provider<SendDeviceCommandUseCase>(
  (ref) => SendDeviceCommandUseCase(ref.watch(deviceRepositoryProvider)),
);
