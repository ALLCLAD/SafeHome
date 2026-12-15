import '../../../dashboard/domain/entities/device.dart';

/// Déclencheur d'une routine.
sealed class RoutineTrigger {
  const RoutineTrigger();
}

/// Tous les jours à heure fixe (expression cron Spring à 6 champs).
final class TimeTrigger extends RoutineTrigger {
  const TimeTrigger({required this.hour, required this.minute});

  final int hour;
  final int minute;

  String toCron() => '0 $minute $hour * * ?';

  /// Lit « s m h … » ; `null` si l'expression n'est pas quotidienne simple.
  static TimeTrigger? fromCron(String? cron) {
    final fields = cron?.trim().split(RegExp(r'\s+')) ?? const [];
    if (fields.length < 6) return null;
    final minute = int.tryParse(fields[1]);
    final hour = int.tryParse(fields[2]);
    if (minute == null || hour == null) return null;
    if (minute < 0 || minute > 59 || hour < 0 || hour > 23) return null;
    return TimeTrigger(hour: hour, minute: minute);
  }
}

/// Déclenchement par un capteur (mouvement, fumée, fuite d'eau…).
final class EventTrigger extends RoutineTrigger {
  const EventTrigger({required this.label, this.sensorId, this.sensorType});

  /// Description lisible (« Détection mouvement • Garage »).
  final String label;
  final int? sensorId;
  final DeviceType? sensorType;
}

/// Déclencheur non reconnu par l'application (ex. cron complexe créé
/// ailleurs) : affiché tel quel.
final class CustomTrigger extends RoutineTrigger {
  const CustomTrigger(this.label);

  final String label;
}

/// Action exécutée par la routine sur un équipement.
class RoutineAction {
  const RoutineAction({
    required this.label,
    this.deviceId,
    this.command = const {},
  });

  /// Description lisible (« Fermer la porte de garage »).
  final String label;
  final int? deviceId;
  final Map<String, Object?> command;
}

/// Automatisation « QUAND … ALORS … ».
class Routine {
  const Routine({
    required this.id,
    required this.name,
    required this.trigger,
    required this.action,
    required this.isActive,
  });

  final int id;
  final String name;
  final RoutineTrigger trigger;
  final RoutineAction action;
  final bool isActive;

  /// Règle de sécurité critique (réaction à la fumée).
  bool get isHighPriority => switch (trigger) {
    EventTrigger(:final sensorType) => sensorType == DeviceType.smokeSensor,
    TimeTrigger() || CustomTrigger() => false,
  };

  Routine copyWith({bool? isActive}) => Routine(
    id: id,
    name: name,
    trigger: trigger,
    action: action,
    isActive: isActive ?? this.isActive,
  );
}

/// Routine en cours de création (avant attribution d'un identifiant).
class RoutineDraft {
  const RoutineDraft({
    required this.name,
    required this.trigger,
    required this.action,
  });

  final String name;
  final RoutineTrigger trigger;
  final RoutineAction action;
}
