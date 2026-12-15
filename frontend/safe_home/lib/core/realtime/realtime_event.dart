/// Nature d'un évènement temps réel publié sur le broker MQTT.
enum RealtimeEventKind {
  /// Ordre ou état d'un actionneur (lumière, porte, volet, thermostat).
  deviceState,

  /// État d'un capteur (fumée, fuite d'eau, mouvement) : une alerte peut suivre.
  sensor,

  /// Alarme générale (bouton d'urgence).
  alarm,

  /// Scénario ou routine exécuté.
  automation,
}

/// Changement survenu dans la maison, quelle qu'en soit l'origine
/// (maquette 3D, autre téléphone, scénario, routine du backend).
class RealtimeEvent {
  const RealtimeEvent(this.kind, this.topic);

  final RealtimeEventKind kind;
  final String topic;

  bool get affectsDevices => true;

  bool get affectsAlerts =>
      kind == RealtimeEventKind.sensor || kind == RealtimeEventKind.alarm;

  static const _sensorTopics = {'smoke', 'water', 'pir', 'motion'};

  /// Interprète un topic `{prefix}/home/...` ; null si sans intérêt.
  static RealtimeEvent? fromTopic(String topic, String prefix) {
    if (!topic.startsWith('$prefix/home/')) return null;
    final parts = topic.substring(prefix.length + 1).split('/');
    // home/security/alarm
    if (parts.length == 3 && parts[1] == 'security' && parts[2] == 'alarm') {
      return RealtimeEvent(RealtimeEventKind.alarm, topic);
    }
    // home/scenarios/active, home/routines/{id}/run
    if (parts[1] == 'scenarios' || parts[1] == 'routines') {
      return RealtimeEvent(RealtimeEventKind.automation, topic);
    }
    // home/{zone}/{device}/{set|status} ; home/system/sync/status ignoré
    if (parts.length == 4 &&
        parts[1] != 'system' &&
        (parts[3] == 'set' || parts[3] == 'status')) {
      return RealtimeEvent(
        _sensorTopics.contains(parts[2])
            ? RealtimeEventKind.sensor
            : RealtimeEventKind.deviceState,
        topic,
      );
    }
    return null;
  }
}
