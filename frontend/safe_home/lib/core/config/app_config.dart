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

  static const Duration connectTimeout = Duration(seconds: 15);

  /// Large pour absorber le réveil du serveur Render après une période
  /// d'inactivité, qui peut prendre près d'une minute.
  static const Duration receiveTimeout = Duration(seconds: 60);
}
