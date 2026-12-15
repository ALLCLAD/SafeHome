import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/security_remote_datasource.dart';
import '../../data/repositories_impl/security_repository_impl.dart';
import '../../domain/repositories/security_repository.dart';
import '../../domain/usecases/get_alerts_usecase.dart';
import '../../domain/usecases/resolve_alert_usecase.dart';
import '../../domain/usecases/resolve_all_alerts_usecase.dart';
import '../../domain/usecases/simulate_incident_usecase.dart';
import '../../domain/usecases/trigger_emergency_lockdown_usecase.dart';

// Câblage des dépendances de la feature `surveillance`.

final securityRemoteDataSourceProvider = Provider<SecurityRemoteDataSource>(
  (ref) => SecurityRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final securityRepositoryProvider = Provider<SecurityRepository>(
  (ref) => SecurityRepositoryImpl(ref.watch(securityRemoteDataSourceProvider)),
);

final getAlertsUseCaseProvider = Provider<GetAlertsUseCase>(
  (ref) => GetAlertsUseCase(ref.watch(securityRepositoryProvider)),
);

final resolveAlertUseCaseProvider = Provider<ResolveAlertUseCase>(
  (ref) => ResolveAlertUseCase(ref.watch(securityRepositoryProvider)),
);

final resolveAllAlertsUseCaseProvider = Provider<ResolveAllAlertsUseCase>(
  (ref) => ResolveAllAlertsUseCase(ref.watch(securityRepositoryProvider)),
);

final triggerEmergencyLockdownUseCaseProvider =
    Provider<TriggerEmergencyLockdownUseCase>(
      (ref) => TriggerEmergencyLockdownUseCase(
        ref.watch(securityRepositoryProvider),
      ),
    );

final simulateIncidentUseCaseProvider = Provider<SimulateIncidentUseCase>(
  (ref) => SimulateIncidentUseCase(ref.watch(securityRepositoryProvider)),
);
