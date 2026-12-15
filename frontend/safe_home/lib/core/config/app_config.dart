/// Configuration d'environnement injectée à la compilation.
///
/// Par défaut, l'application utilise le backend hébergé sur Render.
/// Pour viser un backend local (émulateur Android) :
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api`
abstract final class AppConfig {
  /// URL racine de l'API Spring Boot (préfixe `/api` inclus).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://safehome-l5c9.onrender.com/api',
  );

  /// Broker MQTT partagé avec le backend et la maquette 3D (temps réel).
  static const String mqttHost = String.fromEnvironment(
    'MQTT_HOST',
    defaultValue: 'broker.hivemq.com',
  );
  static const int mqttPort = int.fromEnvironment(
    'MQTT_PORT',
    defaultValue: 1883,
  );

  /// Variante WebSocket sécurisée, pour la version web.
  static const String mqttWebSocketUrl = 'wss://broker.hivemq.com/mqtt';
  static const int mqttWebSocketPort = 8884;

  /// Préfixe des topics ; remplacé par celui annoncé par `/api/health`.
  static const String mqttTopicPrefix = String.fromEnvironment(
    'MQTT_TOPIC_PREFIX',
    defaultValue: 'safehome_charo_x789',
  );

  static const Duration connectTimeout = Duration(seconds: 15);

  /// Large pour absorber le réveil du serveur Render après une période
  /// d'inactivité, qui peut prendre près d'une minute.
  static const Duration receiveTimeout = Duration(seconds: 60);
}
