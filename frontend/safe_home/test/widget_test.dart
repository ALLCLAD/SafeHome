import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:safe_home/core/error/failures.dart';
import 'package:safe_home/core/theme/app_theme.dart';
import 'package:safe_home/core/utils/validators.dart';
import 'package:safe_home/core/widgets/primary_action_button.dart';
import 'package:safe_home/core/widgets/safe_text_field.dart';
import 'package:safe_home/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:safe_home/features/profile/presentation/screens/profile_screen.dart';

import 'helpers/auth_fakes.dart';
import 'helpers/test_app.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: Form(child: child)),
);

void main() {
  Future<void> fillLoginForm(WidgetTester tester) async {
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'alex.dupont@safehome.fr',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password1234');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
  }

  testWidgets("sans session, l'application ouvre l'écran de connexion", (
    tester,
  ) async {
    await pumpSafeHomeApp(tester, TestRepositories());

    expect(find.text('Adresse email'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });

  testWidgets('session mémorisée → tableau de bord directement', (
    tester,
  ) async {
    await pumpSafeHomeApp(
      tester,
      TestRepositories(auth: FakeAuthRepository(restoredUser: testUser)),
    );

    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('le formulaire de connexion affiche les erreurs de validation', (
    tester,
  ) async {
    await pumpSafeHomeApp(tester, TestRepositories());

    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text("L'adresse email est requise"), findsOneWidget);
    expect(find.text('Le mot de passe est requis'), findsOneWidget);
  });

  testWidgets('connexion réussie puis déconnexion depuis le profil', (
    tester,
  ) async {
    final repositories = TestRepositories();
    await pumpSafeHomeApp(tester, repositories);

    await fillLoginForm(tester);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(repositories.auth.lastLogin?.rememberMe, isTrue);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Se déconnecter'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ProfileScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Se déconnecter'));
    await tester.pumpAndSettle();

    expect(find.text('Adresse email'), findsOneWidget);
    expect(repositories.auth.logoutCalls, 1);
  });

  testWidgets(
    'identifiants refusés → message affiché, reste sur la connexion',
    (tester) async {
      await pumpSafeHomeApp(
        tester,
        TestRepositories(
          auth: FakeAuthRepository(
            loginFailure: const UnauthorizedFailure(
              'Email ou mot de passe incorrect.',
            ),
          ),
        ),
      );

      await fillLoginForm(tester);

      expect(find.text('Email ou mot de passe incorrect.'), findsOneWidget);
      expect(find.text('Adresse email'), findsOneWidget);
    },
  );

  group('PrimaryActionButton', () {
    testWidgets('déclenche onPressed', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(PrimaryActionButton(label: 'Valider', onPressed: () => taps++)),
      );
      await tester.tap(find.text('Valider'));
      expect(taps, 1);
    });

    testWidgets('isLoading affiche un loader et ignore les clics', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          PrimaryActionButton(
            label: 'Valider',
            isLoading: true,
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Valider'), findsNothing);
      await tester.tap(find.byType(ElevatedButton));
      expect(taps, 0);
    });
  });

  group('SafeTextField', () {
    testWidgets('relaie onChanged, onSuffixTap et le validator', (
      tester,
    ) async {
      final controller = TextEditingController();
      final formKey = GlobalKey<FormState>();
      String? changed;
      var suffixTaps = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Form(
              key: formKey,
              child: SafeTextField(
                label: 'Email',
                controller: controller,
                validator: Validators.email,
                onChanged: (v) => changed = v,
                suffixIcon: Icons.visibility_outlined,
                onSuffixTap: () => suffixTaps++,
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'pas-un-email');
      expect(changed, 'pas-un-email');
      expect(controller.text, 'pas-un-email');

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      expect(suffixTaps, 1);

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text("Format d'adresse email invalide"), findsOneWidget);
    });
  });
}
