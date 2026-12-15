import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/core/notifications/notification_route.dart';
import 'package:safe_home/core/realtime/realtime_event.dart';
import 'package:safe_home/core/router/app_routes.dart';
import 'package:safe_home/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:safe_home/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:safe_home/features/dashboard/domain/entities/zone.dart';
import 'package:safe_home/features/surveillance/domain/entities/alert.dart';
import 'package:safe_home/features/surveillance/domain/entities/incident_type.dart';
import 'package:safe_home/features/surveillance/presentation/screens/alert_detail_screen.dart';
import 'package:safe_home/features/surveillance/presentation/screens/alerts_screen.dart';

import 'helpers/auth_fakes.dart';
import 'helpers/feature_fakes.dart';
import 'helpers/test_app.dart';

/// Gestion des alertes : compteurs, liste filtrée, détail, résolution.
void main() {
  final now = DateTime.now();

  List<Alert> seededAlerts() => [
    Alert(
      id: 1,
      zone: Zone.cuisine,
      severity: AlertSeverity.critical,
      message: 'Fumée détectée en cuisine',
      timestamp: now.subtract(const Duration(minutes: 5)),
      isResolved: false,
    ),
    Alert(
      id: 2,
      zone: Zone.salon,
      severity: AlertSeverity.warning,
      message: 'Mouvement détecté au salon',
      timestamp: now.subtract(const Duration(minutes: 30)),
      isResolved: false,
    ),
    Alert(
      id: 3,
      zone: Zone.chambre,
      severity: AlertSeverity.critical,
      message: 'Fuite d\'eau détectée',
      timestamp: now.subtract(const Duration(days: 1)),
      isResolved: true,
    ),
  ];

  TestRepositories withAlerts() => TestRepositories(
    auth: FakeAuthRepository(restoredUser: testUser),
    security: FakeSecurityRepository(alerts: seededAlerts()),
  );

  final alertsList = find
      .descendant(
        of: find.byType(AlertsScreen),
        matching: find.byType(Scrollable),
      )
      .first;

  /// Cloche → centre de notifications → « Gérer les alertes ».
  Future<void> openAlerts(WidgetTester tester) async {
    await tester.tap(find.byTooltip('2 alertes actives'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    await tester.tap(find.text('Gérer les alertes'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertsScreen), findsOneWidget);
  }

  testWidgets('compteurs : cloche et onglet Sécurité', (tester) async {
    final repositories = withAlerts();
    await pumpSafeHomeApp(tester, repositories);

    // Pastille « 2 » sur la cloche de l'en-tête et sur l'onglet Sécurité.
    expect(find.byTooltip('2 alertes actives'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('2')),
      findsNWidgets(2),
    );
    expect(repositories.push.startCalls, 1);
  });

  testWidgets('liste : filtres, groupes par jour et tout résoudre', (
    tester,
  ) async {
    final repositories = withAlerts();
    await pumpSafeHomeApp(tester, repositories);
    await openAlerts(tester);

    expect(find.text('2 alertes en cours'), findsOneWidget);
    expect(find.text('Actives (2)'), findsOneWidget);
    expect(find.text('Toutes (3)'), findsOneWidget);
    expect(find.text('Critiques (2)'), findsOneWidget);
    expect(find.text('AUJOURD\'HUI'), findsOneWidget);
    expect(find.text('Fuite d\'eau détectée'), findsNothing);

    await tester.tap(find.text('Tout résoudre'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Tout résoudre'));
    await tester.pumpAndSettle();

    expect(repositories.security.resolveAllCalls, 1);
    expect(repositories.security.alerts.every((a) => a.isResolved), isTrue);
    expect(find.text('Aucune alerte en cours'), findsOneWidget);
    // Plus de pastille sur l'onglet Sécurité.
    expect(find.text('2'), findsNothing);
    expect(find.text('Rien à signaler pour ce filtre.'), findsOneWidget);

    await tester.tap(find.text('Toutes (3)'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('HIER'),
      200,
      scrollable: alertsList,
    );
    expect(find.text('HIER'), findsOneWidget);
    expect(find.textContaining('Fuite d\'eau détectée'), findsOneWidget);
  });

  testWidgets('détail : résolution et accès à la pièce', (tester) async {
    final repositories = withAlerts();
    await pumpSafeHomeApp(tester, repositories);
    await openAlerts(tester);

    await tester.tap(find.textContaining('Fumée détectée en cuisine'));
    await tester.pumpAndSettle();
    expect(find.text('Critique'), findsOneWidget);
    expect(find.text('Pièce : ${Zone.cuisine.label}'), findsOneWidget);

    await tester.tap(find.text('Marquer comme résolue'));
    await tester.pumpAndSettle();
    expect(repositories.security.alerts.first.isResolved, isTrue);
    expect(find.text('Résolue'), findsOneWidget);

    await tester.tap(find.text('Voir les équipements : ${Zone.cuisine.label}'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertsScreen), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('nouvelle alerte : bannière quel que soit l\'onglet', (
    tester,
  ) async {
    final repositories = TestRepositories(
      auth: FakeAuthRepository(restoredUser: testUser),
    );
    await pumpSafeHomeApp(tester, repositories);
    expect(find.byType(MaterialBanner), findsNothing);

    // Alerte créée ailleurs (capteur de la maquette) puis signalée en temps
    // réel.
    await repositories.security.simulateIncident(IncidentType.smoke);
    repositories.emitRealtime(RealtimeEventKind.sensor);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialBanner), findsOneWidget);
    await tester.tap(find.text('Voir'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertsScreen), findsOneWidget);
    expect(find.byType(MaterialBanner), findsNothing);
  });

  group('notifications', () {
    test('écran cible selon les données de la notification push', () {
      expect(
        routeForNotification({'type': 'ALERT', 'alertId': '12'}),
        AppRoutes.alertDetail(12),
      );
      expect(
        routeForNotification({'type': 'ALERT', 'alertId': 'x'}),
        AppRoutes.notifications,
      );
      expect(routeForNotification(const {}), AppRoutes.notifications);
    });

    testWidgets('centre de notifications : liste puis détail de l\'alerte', (
      tester,
    ) async {
      await pumpSafeHomeApp(tester, withAlerts());

      await tester.tap(find.byTooltip('2 alertes actives'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsScreen), findsOneWidget);
      expect(find.text('2 alertes en cours'), findsOneWidget);
      expect(find.text('Alerte critique'), findsNWidgets(2));
      expect(find.text('AUJOURD\'HUI'), findsOneWidget);

      await tester.tap(find.text('Mouvement détecté au salon'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDetailScreen), findsOneWidget);
      expect(find.text('Alerte n°2'), findsOneWidget);
      expect(find.text('Pièce : ${Zone.salon.label}'), findsOneWidget);

      // Retour : liste des alertes.
      await tester.tap(find.text('Alertes'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertsScreen), findsOneWidget);
    });

    testWidgets('notification push touchée → détail de l\'alerte', (
      tester,
    ) async {
      final repositories = withAlerts();
      await pumpSafeHomeApp(tester, repositories);

      repositories.push.notifyOpened({'type': 'ALERT', 'alertId': '1'});
      await tester.pumpAndSettle();
      expect(find.byType(AlertDetailScreen), findsOneWidget);
      expect(find.text('Fumée détectée en cuisine'), findsOneWidget);
      expect(find.text('Marquer comme résolue'), findsOneWidget);
    });

    testWidgets('application lancée depuis une notification', (tester) async {
      final repositories = withAlerts();
      repositories.push.launchData = {'type': 'ALERT', 'alertId': '3'};
      await pumpSafeHomeApp(tester, repositories);

      expect(find.byType(AlertDetailScreen), findsOneWidget);
      expect(find.text('Alerte n°3'), findsOneWidget);
      expect(find.text('Résolue'), findsOneWidget);
    });

    testWidgets('alerte inconnue : message « introuvable »', (tester) async {
      final repositories = withAlerts();
      await pumpSafeHomeApp(tester, repositories);

      repositories.push.notifyOpened({'type': 'ALERT', 'alertId': '99'});
      await tester.pumpAndSettle();
      expect(find.text('Alerte introuvable'), findsOneWidget);
    });
  });

  testWidgets('déconnexion : l\'appareil est désabonné des notifications', (
    tester,
  ) async {
    final repositories = withAlerts();
    await pumpSafeHomeApp(tester, repositories);
    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Se déconnecter'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Se déconnecter'));
    await tester.pumpAndSettle();

    expect(repositories.push.unregisterCalls, 1);
  });
}
