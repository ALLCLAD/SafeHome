import '../router/app_routes.dart';

/// Écran à ouvrir pour une notification, d'après ses données
/// (`PushNotificationServiceImpl` côté backend) :
/// - alerte connue → détail de l'alerte ;
/// - sinon → centre de notifications.
String routeForNotification(Map<String, dynamic> data) {
  final alertId = int.tryParse('${data['alertId'] ?? ''}');
  if (data['type'] == 'ALERT' && alertId != null) {
    return AppRoutes.alertDetail(alertId);
  }
  return AppRoutes.notifications;
}
