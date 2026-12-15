/// Télémesure de la connexion au serveur SafeHome.
class SystemStatus {
  const SystemStatus({
    required this.isOnline,
    required this.latency,
    required this.isSecureTransport,
    this.mqttTopicPrefix,
  });

  final bool isOnline;

  /// Temps aller-retour mesuré sur l'appel de santé.
  final Duration latency;

  /// Échanges chiffrés (HTTPS / TLS).
  final bool isSecureTransport;

  /// Préfixe des topics MQTT du hub (identifie l'installation).
  final String? mqttTopicPrefix;
}
