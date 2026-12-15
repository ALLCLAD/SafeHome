import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/features/automations/domain/entities/preset_scenario.dart';
import 'package:safe_home/features/automations/domain/entities/routine.dart';
import 'package:safe_home/features/automations/presentation/widgets/routine_creator_sheet.dart';
import 'package:safe_home/features/dashboard/presentation/widgets/lock_device_cards.dart';
import 'package:safe_home/features/dashboard/presentation/widgets/zone_filter_bar.dart';
import 'package:safe_home/features/surveillance/domain/entities/incident_type.dart';
import 'package:safe_home/features/surveillance/presentation/widgets/activity_log_tile.dart';

import 'helpers/auth_fakes.dart';
import 'helpers/test_app.dart';

/// Parcours de l'application connectée, sur faux repositories.
void main() {
  TestRepositories signedIn() =>
      TestRepositories(auth: FakeAuthRepository(restoredUser: testUser));

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  /// Fait défiler la liste de l'écran courant jusqu'à [finder].
  Future<void> scrollTo(
    WidgetTester tester,
    Finder finder, {
    double delta = 200,
  }) async {
    await tester.scrollUntilVisible(
      finder,
      delta,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('accueil : résumé, filtres et commande d\'un éclairage', (
    tester,
  ) async {
    final repositories = signedIn();
    await pumpSafeHomeApp(tester, repositories);

    // Plus de message d'accueil ni d'avatar dans l'en-tête : seule la cloche.
    expect(find.textContaining('Bonjour'), findsNothing);
    expect(find.bySemanticsLabel('Mon profil'), findsNothing);
    expect(find.byTooltip('Notifications'), findsOneWidget);
    expect(find.text('Tous les appareils connectés (7/7)'), findsOneWidget);
    expect(find.text('Lumière Salon'), findsOneWidget);

    // Filtre « Cuisine » : seule la lumière de la cuisine reste.
    await tester.tap(
      find.descendant(
        of: find.byType(ZoneFilterBar),
        matching: find.text('Cuisine'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lumière Salon'), findsNothing);
    expect(find.text('Lumière Cuisine'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(repositories.devices.commands.single.id, 3);
    expect(repositories.devices.commands.single.state['state'], 'ON');
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('porte d\'entrée : ouverture confirmée, fermeture et verrou', (
    tester,
  ) async {
    final repositories = signedIn();
    await pumpSafeHomeApp(tester, repositories);

    expect(find.text('Serrure Porte d\'Entrée'), findsOneWidget);
    // Accès rapide en haut de l'accueil (la porte de garage a la même carte).
    final door = find.ancestor(
      of: find.text('Serrure Porte d\'Entrée'),
      matching: find.byType(DoorCard),
    );
    Finder inDoor(Finder finder) => find.descendant(of: door, matching: finder);
    expect(inDoor(find.text('Verrouillée')), findsOneWidget);

    // Ouverture : confirmation demandée, rien n'est envoyé si annulée.
    await tester.tap(inDoor(find.text('Ouvrir la porte')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(repositories.devices.commands, isEmpty);

    await tester.tap(inDoor(find.text('Ouvrir la porte')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Ouvrir'));
    await tester.pumpAndSettle();
    expect(repositories.devices.commands.last.id, 7);
    expect(repositories.devices.commands.last.state, {
      'state': 'OPEN',
      'open': true,
    });
    expect(inDoor(find.text('Ouverte')), findsOneWidget);
    // Porte ouverte : pas de bouton de verrou.
    expect(inDoor(find.byTooltip('Verrouiller')), findsNothing);

    // Fermeture (sans confirmation) : la porte est reverrouillée.
    await tester.tap(inDoor(find.text('Fermer la porte')));
    await tester.pumpAndSettle();
    expect(repositories.devices.commands.last.state, {
      'state': 'LOCKED',
      'open': false,
    });

    // Déverrouillage sans ouvrir.
    await tester.tap(inDoor(find.byTooltip('Déverrouiller')));
    await tester.pumpAndSettle();
    expect(repositories.devices.commands.last.state, {
      'state': 'UNLOCKED',
      'open': false,
    });
    expect(inDoor(find.text('Déverrouillée')), findsOneWidget);
  });

  testWidgets('thermostat : ouverture du détail et réglage de la consigne', (
    tester,
  ) async {
    final repositories = signedIn();
    await pumpSafeHomeApp(tester, repositories);

    await scrollTo(tester, find.text('Mode Confort'));
    await tester.tap(find.text('Mode Confort'));
    await tester.pumpAndSettle();

    expect(find.text('CONSIGNE'), findsOneWidget);
    expect(find.text('21.0'), findsOneWidget);
    expect(find.text('En chauffe'), findsOneWidget);

    await tester.tap(find.byTooltip('Augmenter la consigne'));
    await tester.pumpAndSettle();
    expect(find.text('21.5'), findsOneWidget);
    expect(repositories.devices.commands.last.state['target_temp'], 21.5);

    await scrollTo(tester, find.text('Éco'));
    await tester.tap(find.text('Éco'));
    await tester.pumpAndSettle();
    expect(repositories.devices.commands.last.state['mode'], 'MANUAL');
    expect(repositories.devices.commands.last.state['target_temp'], 19.0);
  });

  testWidgets('sécurité : simulation d\'incident puis résolution', (
    tester,
  ) async {
    final repositories = signedIn();
    await pumpSafeHomeApp(tester, repositories);
    await openTab(tester, 'Sécurité');

    expect(find.text('Maison entièrement sécurisée'), findsOneWidget);
    expect(find.text('Aucune activité'), findsOneWidget);

    await scrollTo(tester, find.text('Simuler Détection Fumée'));
    await tester.tap(find.text('Simuler Détection Fumée'));
    await tester.pumpAndSettle();

    expect(repositories.security.simulated, [IncidentType.smoke]);
    expect(
      find.descendant(
        of: find.byType(ActivityLogTile),
        matching: find.textContaining('Fumée détectée en cuisine'),
      ),
      findsOneWidget,
    );
    await scrollTo(tester, find.text('1 alerte en cours'), delta: -200);

    await scrollTo(tester, find.text('Résoudre'));
    await tester.tap(find.text('Résoudre'));
    await tester.pumpAndSettle();
    expect(find.text('Résoudre'), findsNothing);
    expect(repositories.security.alerts.single.isResolved, isTrue);
  });

  testWidgets('sécurité : le verrouillage d\'urgence demande confirmation', (
    tester,
  ) async {
    final repositories = signedIn();
    await pumpSafeHomeApp(tester, repositories);
    await openTab(tester, 'Sécurité');

    await tester.tap(find.text('Verrouillage d\'urgence'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(repositories.security.emergencyCalls, 0);

    await tester.tap(find.text('Verrouillage d\'urgence'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Verrouiller'));
    await tester.pumpAndSettle();
    expect(repositories.security.emergencyCalls, 1);
  });

  testWidgets('routines : scénario 1 clic et création d\'une routine', (
    tester,
  ) async {
    final repositories = signedIn();
    await pumpSafeHomeApp(tester, repositories);
    await openTab(tester, 'Routines');

    expect(find.text('Aucune routine'), findsOneWidget);

    await tester.tap(find.text('Activer').first);
    await tester.pumpAndSettle();
    expect(repositories.automations.triggered, [PresetScenario.departure]);

    // Le snackbar du scénario ne doit pas masquer le bouton flottant.
    expect(find.byType(SnackBar), findsWidgets);
    await tester.tap(find.text('Nouvelle routine'));
    await tester.pumpAndSettle();
    expect(find.text('Créer une routine'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Fermeture du soir');
    await tester.pumpAndSettle();

    final sheetScrollable = find
        .descendant(
          of: find.byType(RoutineCreatorSheet),
          matching: find.byType(Scrollable),
        )
        .first;
    final picker = find.byType(DropdownButtonFormField<int>);
    await tester.scrollUntilVisible(picker, 150, scrollable: sheetScrollable);
    await tester.pumpAndSettle();
    await tester.tap(picker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Porte de Garage • Garage').last);
    await tester.pumpAndSettle();

    final save = find.text('Enregistrer la routine');
    await tester.scrollUntilVisible(save, 150, scrollable: sheetScrollable);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Créer une routine'), findsNothing);
    final created = repositories.automations.routines.single;
    expect(created.name, 'Fermeture du soir');
    expect(created.trigger, isA<TimeTrigger>());
    expect(created.action.command, {'state': 'LOCKED', 'open': false});
    expect(find.text('Fermeture du soir'), findsOneWidget);
    expect(find.text('Règles actives (1)'), findsOneWidget);
  });

  testWidgets('profil : télémesure et journal d\'audit', (tester) async {
    await pumpSafeHomeApp(tester, signedIn());
    await openTab(tester, 'Profil');

    expect(find.text('Alex Dupont'), findsOneWidget);
    expect(find.text('14 ms'), findsOneWidget);
    expect(find.text('TLS actif'), findsOneWidget);

    await scrollTo(tester, find.text('Journal d\'Audit complet'));
    await tester.tap(find.text('Journal d\'Audit complet'));
    await tester.pumpAndSettle();

    expect(find.text('Journal d\'Audit'), findsOneWidget);
    expect(find.text('Connexion'), findsOneWidget);
  });

  testWidgets('tous les écrans s\'affichent sans débordement sur 360 px', (
    tester,
  ) async {
    final repositories = signedIn();
    await pumpSafeHomeApp(
      tester,
      repositories,
      screenSize: const Size(360, 740),
    );

    Future<void> scrollToEnd() async {
      final scrollable = find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first;
      await tester.drag(scrollable, const Offset(0, -3000));
      await tester.pumpAndSettle();
    }

    await scrollToEnd();
    for (final tab in ['Sécurité', 'Routines', 'Profil']) {
      await openTab(tester, tab);
      await scrollToEnd();
    }

    // Retour à l'accueil, remonté en haut, puis détail du thermostat.
    await openTab(tester, 'Accueil');
    await tester.drag(
      find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
      const Offset(0, 3000),
    );
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Mode Confort'));
    await tester.tap(find.text('Mode Confort'));
    await tester.pumpAndSettle();
    await scrollToEnd();
    expect(tester.takeException(), isNull);
  });
}
