import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/core/error/failures.dart';
import 'package:safe_home/features/automations/data/models/routine_model.dart';
import 'package:safe_home/features/automations/domain/entities/routine.dart';
import 'package:safe_home/features/automations/domain/entities/routine_action_catalog.dart';
import 'package:safe_home/features/automations/domain/usecases/create_routine_usecase.dart';
import 'package:safe_home/features/dashboard/domain/entities/device.dart';

import '../../helpers/feature_fakes.dart';

void main() {
  final devices = sampleDevices();
  final garage = devices.firstWhere((d) => d.isGarageDoor);
  final motion = devices.firstWhere((d) => d.type == DeviceType.motionSensor);

  group('TimeTrigger', () {
    test('cron Spring quotidien aller-retour', () {
      const trigger = TimeTrigger(hour: 22, minute: 5);
      expect(trigger.toCron(), '0 5 22 * * ?');
      final parsed = TimeTrigger.fromCron('0 5 22 * * ?')!;
      expect((parsed.hour, parsed.minute), (22, 5));
    });

    test('cron complexe non interprété', () {
      expect(TimeTrigger.fromCron('0 */5 * * * ?'), isNull);
      expect(TimeTrigger.fromCron(null), isNull);
    });
  });

  group('RoutineActionCatalog', () {
    test('porte de garage : Fermer / Ouvrir avec état complet', () {
      final options = RoutineActionCatalog.optionsFor(garage);
      expect(options.map((o) => o.verb), ['Fermer', 'Ouvrir']);
      expect(options.first.action.label, 'Fermer porte de Garage');
      expect(options.last.action.command, {'state': 'OPEN', 'open': true});
      expect(options.first.action.deviceId, garage.id);
    });

    test('capteur → déclencheur événementiel', () {
      final trigger = RoutineActionCatalog.triggerFor(motion);
      expect(trigger.label, 'Détection mouvement • Garage');
      expect(trigger.sensorType, DeviceType.motionSensor);
    });
  });

  group('RoutineModel', () {
    test('brouillon → requête → réponse : routine équivalente', () {
      final draft = RoutineDraft(
        name: 'Fermeture du soir',
        trigger: const TimeTrigger(hour: 22, minute: 0),
        action: RoutineActionCatalog.optionsFor(garage).first.action,
      );
      final request = RoutineModel.toRequestJson(draft);
      expect(request['triggerType'], 'TIME');
      expect(request['cronExpression'], '0 0 22 * * ?');

      final routine = RoutineModel.fromJson({'id': 7, ...request});
      expect(routine.name, 'Fermeture du soir');
      expect(routine.trigger, isA<TimeTrigger>());
      expect(routine.action.label, draft.action.label);
      expect(routine.action.command, {'state': 'LOCKED', 'open': false});
      expect(routine.isActive, isTrue);
    });

    test('déclencheur fumée → priorité haute', () {
      final routine = RoutineModel.fromJson({
        'id': 1,
        'name': 'Protocole d\'évacuation',
        'triggerType': 'EVENT',
        'conditionExpr': jsonEncode({
          'sensorType': 'SMOKE_SENSOR',
          'label': 'Détection fumée • Cuisine',
        }),
        'actionPayload': 'Déclencher sirène',
        'isActive': true,
      });
      expect(routine.isHighPriority, isTrue);
      expect(routine.action.label, 'Déclencher sirène');
    });

    test('contenus libres créés ailleurs affichés tels quels', () {
      final routine = RoutineModel.fromJson({
        'id': 2,
        'name': 'Legacy',
        'triggerType': 'TIME',
        'cronExpression': '0 */5 * * * ?',
        'actionPayload': '{"state": "OFF"}',
        'isActive': false,
      });
      expect(routine.trigger, isA<CustomTrigger>());
      expect(routine.action.label, 'Action');
    });
  });

  group('CreateRoutineUseCase', () {
    final useCase = CreateRoutineUseCase(FakeAutomationRepository());
    final action = RoutineActionCatalog.optionsFor(garage).first.action;

    test('nom obligatoire', () {
      expect(
        () => useCase(
          RoutineDraft(
            name: '   ',
            trigger: const TimeTrigger(hour: 8, minute: 0),
            action: action,
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('équipement cible obligatoire', () {
      expect(
        () => useCase(
          const RoutineDraft(
            name: 'Test',
            trigger: TimeTrigger(hour: 8, minute: 0),
            action: RoutineAction(label: 'Rien'),
          ),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('nom nettoyé avant enregistrement', () async {
      final routine = await useCase(
        RoutineDraft(
          name: '  Réveil  ',
          trigger: const TimeTrigger(hour: 7, minute: 0),
          action: action,
        ),
      );
      expect(routine.name, 'Réveil');
    });
  });
}
