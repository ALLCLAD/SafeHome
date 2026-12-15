import 'dart:convert';

import '../../../dashboard/domain/entities/device.dart';
import '../../domain/entities/preset_scenario.dart';
import '../../domain/entities/routine.dart';

/// Conversion des DTO `RoutineResponse` / `RoutineRequest`.
///
/// `conditionExpr` et `actionPayload` sont des chaînes libres côté
/// backend : l'application y range du JSON structuré, et affiche tel quel
/// tout contenu qu'elle ne sait pas interpréter.
abstract final class RoutineModel {
  static Routine fromJson(Map<String, dynamic> json) {
    return Routine(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? 'Routine',
      trigger: _triggerFromJson(json),
      action: _actionFromPayload(json['actionPayload'] as String?),
      isActive: (json['isActive'] as bool?) ?? false,
    );
  }

  static Map<String, dynamic> toRequestJson(RoutineDraft draft) {
    final trigger = draft.trigger;
    return {
      'name': draft.name,
      'triggerType': trigger is TimeTrigger ? 'TIME' : 'EVENT',
      'cronExpression': trigger is TimeTrigger ? trigger.toCron() : null,
      'conditionExpr': switch (trigger) {
        EventTrigger() => jsonEncode({
          'sensorId': trigger.sensorId,
          'sensorType': trigger.sensorType?.apiValue,
          'label': trigger.label,
        }),
        CustomTrigger() => trigger.label,
        TimeTrigger() => null,
      },
      'actionPayload': jsonEncode({
        'deviceId': draft.action.deviceId,
        'command': draft.action.command,
        'label': draft.action.label,
      }),
      'isActive': true,
    };
  }

  static ScenarioResult scenarioResultFromJson(Map<String, dynamic> json) {
    return ScenarioResult(
      message: (json['message'] as String?) ?? 'Scénario exécuté.',
      actionsApplied: [
        for (final action in (json['actionsApplied'] as List?) ?? const [])
          action.toString(),
      ],
    );
  }

  static RoutineTrigger _triggerFromJson(Map<String, dynamic> json) {
    final cron = json['cronExpression'] as String?;
    final condition = json['conditionExpr'] as String?;

    if (json['triggerType'] == 'TIME') {
      return TimeTrigger.fromCron(cron) ??
          CustomTrigger('Planifiée${cron == null ? '' : ' ($cron)'}');
    }
    final decoded = _decodeObject(condition);
    if (decoded != null) {
      return EventTrigger(
        label: (decoded['label'] as String?) ?? 'Événement capteur',
        sensorId: (decoded['sensorId'] as num?)?.toInt(),
        sensorType: DeviceType.fromApi(decoded['sensorType'] as String?),
      );
    }
    return CustomTrigger(
      condition == null || condition.isEmpty ? 'Événement' : condition,
    );
  }

  static RoutineAction _actionFromPayload(String? payload) {
    final decoded = _decodeObject(payload);
    if (decoded == null) {
      return RoutineAction(label: payload ?? 'Action');
    }
    final command = decoded['command'];
    return RoutineAction(
      label: (decoded['label'] as String?) ?? 'Action',
      deviceId: (decoded['deviceId'] as num?)?.toInt(),
      command: command is Map<String, dynamic> ? command : const {},
    );
  }

  static Map<String, dynamic>? _decodeObject(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}
