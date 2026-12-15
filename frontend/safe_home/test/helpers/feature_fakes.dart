import 'package:dio/dio.dart';
import 'package:safe_home/core/notifications/push_notification_service.dart';
import 'package:safe_home/core/error/failures.dart';
import 'package:safe_home/features/automations/domain/entities/preset_scenario.dart';
import 'package:safe_home/features/automations/domain/entities/routine.dart';
import 'package:safe_home/features/automations/domain/repositories/automation_repository.dart';
import 'package:safe_home/features/dashboard/domain/entities/device.dart';
import 'package:safe_home/features/dashboard/domain/entities/zone.dart';
import 'package:safe_home/features/dashboard/domain/repositories/device_repository.dart';
import 'package:safe_home/features/profile/domain/entities/audit_entry.dart';
import 'package:safe_home/features/profile/domain/entities/system_status.dart';
import 'package:safe_home/features/profile/domain/repositories/profile_repository.dart';
import 'package:safe_home/features/surveillance/domain/entities/alert.dart';
import 'package:safe_home/features/surveillance/domain/entities/incident_type.dart';
import 'package:safe_home/features/surveillance/domain/repositories/security_repository.dart';

/// Jeu d'équipements proche des données d'initialisation du backend.
List<Device> sampleDevices() => const [
  Device(
    id: 1,
    name: 'Lumière Salon',
    zone: Zone.salon,
    type: DeviceType.light,
    state: {'state': 'ON', 'brightness': 80},
    isOnline: true,
  ),
  Device(
    id: 2,
    name: 'Thermostat Salon',
    zone: Zone.salon,
    type: DeviceType.thermostat,
    state: {'target_temp': 21.0, 'current_temp': 20.5},
    isOnline: true,
  ),
  Device(
    id: 3,
    name: 'Lumière Cuisine',
    zone: Zone.cuisine,
    type: DeviceType.light,
    state: {'state': 'OFF', 'brightness': 100},
    isOnline: true,
  ),
  Device(
    id: 4,
    name: 'Volet Roulant Chambre',
    zone: Zone.chambre,
    type: DeviceType.shutter,
    state: {'position': 0},
    isOnline: true,
  ),
  Device(
    id: 5,
    name: 'Porte de Garage',
    zone: Zone.garage,
    type: DeviceType.lock,
    state: {'state': 'LOCKED'},
    isOnline: true,
  ),
  Device(
    id: 6,
    name: 'Détecteur Mouvement Garage',
    zone: Zone.garage,
    type: DeviceType.motionSensor,
    state: {'motion': false},
    isOnline: true,
  ),
  Device(
    id: 7,
    name: 'Serrure Porte d\'Entrée',
    zone: Zone.salon,
    type: DeviceType.lock,
    state: {'state': 'LOCKED', 'open': false},
    isOnline: true,
  ),
];

class FakeDeviceRepository implements DeviceRepository {
  FakeDeviceRepository({List<Device>? devices, this.commandFailure})
    : devices = devices ?? sampleDevices();

  List<Device> devices;
  Failure? commandFailure;
  final List<({int id, Map<String, Object?> state})> commands = [];

  @override
  Future<List<Device>> getDevices() async => devices;

  @override
  Future<Device> sendCommand(int deviceId, Map<String, Object?> state) async {
    commands.add((id: deviceId, state: state));
    final failure = commandFailure;
    if (failure != null) throw failure;
    final device = devices.firstWhere((d) => d.id == deviceId);
    final updated = device.copyWith(state: state);
    devices = [for (final d in devices) d.id == deviceId ? updated : d];
    return updated;
  }
}

class FakeSecurityRepository implements SecurityRepository {
  FakeSecurityRepository({List<Alert>? alerts}) : alerts = alerts ?? [];

  List<Alert> alerts;
  int emergencyCalls = 0;
  final List<IncidentType> simulated = [];

  Alert _newAlert(String message, AlertSeverity severity) => Alert(
    id: alerts.length + 100,
    severity: severity,
    message: message,
    timestamp: DateTime(2026, 12, 15, 10),
    isResolved: false,
  );

  @override
  Future<List<Alert>> getAlerts() async => alerts;

  @override
  Future<Alert> resolveAlert(int alertId) async {
    final alert = alerts.firstWhere((a) => a.id == alertId);
    final resolved = Alert(
      id: alert.id,
      zone: alert.zone,
      severity: alert.severity,
      message: alert.message,
      timestamp: alert.timestamp,
      isResolved: true,
    );
    alerts = [for (final a in alerts) a.id == alertId ? resolved : a];
    return resolved;
  }

  int resolveAllCalls = 0;

  @override
  Future<int> resolveAllAlerts() async {
    resolveAllCalls++;
    final active = alerts.where((a) => a.isActive).length;
    alerts = [
      for (final a in alerts)
        Alert(
          id: a.id,
          zone: a.zone,
          severity: a.severity,
          message: a.message,
          timestamp: a.timestamp,
          isResolved: true,
        ),
    ];
    return active;
  }

  @override
  Future<Alert> triggerEmergencyLockdown() async {
    emergencyCalls++;
    final alert = _newAlert(
      'Bouton d\'urgence déclenché',
      AlertSeverity.critical,
    );
    alerts = [alert, ...alerts];
    return alert;
  }

  @override
  Future<Alert> simulateIncident(IncidentType incident) async {
    simulated.add(incident);
    final alert = _newAlert(incident.message, incident.severity);
    alerts = [alert, ...alerts];
    return alert;
  }
}

class FakeAutomationRepository implements AutomationRepository {
  FakeAutomationRepository({List<Routine>? routines})
    : routines = routines ?? [];

  List<Routine> routines;
  final List<PresetScenario> triggered = [];
  Failure? toggleFailure;

  @override
  Future<List<Routine>> getRoutines() async => routines;

  @override
  Future<Routine> createRoutine(RoutineDraft draft) async {
    final routine = Routine(
      id: routines.length + 1,
      name: draft.name,
      trigger: draft.trigger,
      action: draft.action,
      isActive: true,
    );
    routines = [...routines, routine];
    return routine;
  }

  @override
  Future<Routine> toggleRoutine(int routineId) async {
    final failure = toggleFailure;
    if (failure != null) throw failure;
    final routine = routines.firstWhere((r) => r.id == routineId);
    final toggled = routine.copyWith(isActive: !routine.isActive);
    routines = [for (final r in routines) r.id == routineId ? toggled : r];
    return toggled;
  }

  @override
  Future<void> deleteRoutine(int routineId) async {
    routines = [
      for (final r in routines)
        if (r.id != routineId) r,
    ];
  }

  @override
  Future<ScenarioResult> triggerScenario(PresetScenario scenario) async {
    triggered.add(scenario);
    return ScenarioResult(
      message: 'Scénario ${scenario.apiValue} exécuté avec succès',
      actionsApplied: const ['Lumières éteintes'],
    );
  }
}

class FakeProfileRepository implements ProfileRepository {
  @override
  Future<SystemStatus> getSystemStatus() async => const SystemStatus(
    isOnline: true,
    latency: Duration(milliseconds: 14),
    isSecureTransport: true,
    mqttTopicPrefix: 'safehome_test',
  );

  @override
  Future<List<AuditEntry>> getAuditLog() async => [
    AuditEntry(
      id: 1,
      actor: 'user@safehome.com',
      action: 'CONNEXION',
      timestamp: DateTime(2026, 12, 15, 9),
    ),
  ];
}

/// Notifications push factices : ni Firebase ni réseau en test.
class FakePushNotificationService extends PushNotificationService {
  FakePushNotificationService() : super(dio: Dio());

  int startCalls = 0;
  int unregisterCalls = 0;

  @override
  Future<void> start() async => startCalls++;

  @override
  Future<void> unregister() async => unregisterCalls++;

  /// Données de la notification ayant lancé l'application.
  Map<String, dynamic>? launchData;

  @override
  Map<String, dynamic>? takeLaunchData() {
    final data = launchData;
    launchData = null;
    return data;
  }
}
