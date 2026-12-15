import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/automation_remote_datasource.dart';
import '../../data/repositories_impl/automation_repository_impl.dart';
import '../../domain/repositories/automation_repository.dart';
import '../../domain/usecases/create_routine_usecase.dart';
import '../../domain/usecases/delete_routine_usecase.dart';
import '../../domain/usecases/get_routines_usecase.dart';
import '../../domain/usecases/toggle_routine_usecase.dart';
import '../../domain/usecases/trigger_scenario_usecase.dart';

// Câblage des dépendances de la feature `automations`.

final automationRemoteDataSourceProvider = Provider<AutomationRemoteDataSource>(
  (ref) => AutomationRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final automationRepositoryProvider = Provider<AutomationRepository>(
  (ref) =>
      AutomationRepositoryImpl(ref.watch(automationRemoteDataSourceProvider)),
);

final getRoutinesUseCaseProvider = Provider<GetRoutinesUseCase>(
  (ref) => GetRoutinesUseCase(ref.watch(automationRepositoryProvider)),
);

final createRoutineUseCaseProvider = Provider<CreateRoutineUseCase>(
  (ref) => CreateRoutineUseCase(ref.watch(automationRepositoryProvider)),
);

final toggleRoutineUseCaseProvider = Provider<ToggleRoutineUseCase>(
  (ref) => ToggleRoutineUseCase(ref.watch(automationRepositoryProvider)),
);

final deleteRoutineUseCaseProvider = Provider<DeleteRoutineUseCase>(
  (ref) => DeleteRoutineUseCase(ref.watch(automationRepositoryProvider)),
);

final triggerScenarioUseCaseProvider = Provider<TriggerScenarioUseCase>(
  (ref) => TriggerScenarioUseCase(ref.watch(automationRepositoryProvider)),
);
