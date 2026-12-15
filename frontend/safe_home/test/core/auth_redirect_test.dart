import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/core/router/app_routes.dart';
import 'package:safe_home/core/router/auth_redirect.dart';
import 'package:safe_home/features/auth/presentation/providers/auth_state.dart';

import '../helpers/auth_fakes.dart';

void main() {
  group('authRedirect', () {
    test('vérification de session → écran de démarrage', () {
      expect(
        authRedirect(const AuthChecking(), AppRoutes.dashboard),
        AppRoutes.splash,
      );
      expect(authRedirect(const AuthChecking(), AppRoutes.splash), isNull);
    });

    test('non connecté → écran de connexion', () {
      expect(
        authRedirect(const Unauthenticated(), AppRoutes.splash),
        AppRoutes.login,
      );
      expect(
        authRedirect(const Unauthenticated(), AppRoutes.profile),
        AppRoutes.login,
      );
      expect(authRedirect(const Unauthenticated(), AppRoutes.login), isNull);
    });

    test('connexion en cours → reste sur la connexion', () {
      expect(authRedirect(const Authenticating(), AppRoutes.login), isNull);
    });

    test('connecté → tableau de bord, sans bloquer les autres écrans', () {
      const auth = Authenticated(testUser);
      expect(authRedirect(auth, AppRoutes.login), AppRoutes.dashboard);
      expect(authRedirect(auth, AppRoutes.splash), AppRoutes.dashboard);
      expect(authRedirect(auth, AppRoutes.profile), isNull);
    });
  });
}
