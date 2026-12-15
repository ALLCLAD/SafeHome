import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../data/repositories_impl/profile_repository_impl.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/get_audit_log_usecase.dart';
import '../../domain/usecases/get_system_status_usecase.dart';

// Câblage des dépendances de la feature `profile`.

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>(
  (ref) => ProfileRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepositoryImpl(ref.watch(profileRemoteDataSourceProvider)),
);

final getSystemStatusUseCaseProvider = Provider<GetSystemStatusUseCase>(
  (ref) => GetSystemStatusUseCase(ref.watch(profileRepositoryProvider)),
);

final getAuditLogUseCaseProvider = Provider<GetAuditLogUseCase>(
  (ref) => GetAuditLogUseCase(ref.watch(profileRepositoryProvider)),
);
