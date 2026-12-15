/// Chemins de navigation centralisés (aucune chaîne en dur dans les écrans).
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';

  /// Centre de notifications (plein écran, au-dessus des onglets).
  static const String notifications = '/notifications';

  // Onglets de la barre de navigation (StatefulShellRoute).
  static const String dashboard = '/dashboard';
  static const String surveillance = '/surveillance';
  static const String automations = '/automations';
  static const String profile = '/profile';

  // Sous-écrans.
  static const String thermostatSegment = 'thermostat/:id';
  static const String auditSegment = 'audit';
  static const String auditLog = '$profile/$auditSegment';
  static const String alertsSegment = 'alertes';
  static const String alerts = '$surveillance/$alertsSegment';
  static const String alertDetailSegment = ':id';

  /// Paramètre de requête ouvrant le créateur de routine sur un équipement.
  static const String newRoutineParam = 'nouvelle-routine';

  static String thermostatDetail(int deviceId) =>
      '$dashboard/thermostat/$deviceId';

  static String alertDetail(int alertId) => '$alerts/$alertId';

  static String newRoutineFor(int deviceId) =>
      '$automations?$newRoutineParam=$deviceId';
}
