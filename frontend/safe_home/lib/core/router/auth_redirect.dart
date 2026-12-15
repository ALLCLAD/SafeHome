import '../../features/auth/presentation/providers/auth_state.dart';
import 'app_routes.dart';

/// Règles de redirection selon l'état d'authentification (fonction pure).
///
/// - session en cours de vérification → écran de démarrage ;
/// - non connecté → écran de connexion ;
/// - connecté → hors des écrans de démarrage / connexion.
String? authRedirect(AuthState auth, String location) {
  final onSplash = location == AppRoutes.splash;
  final onLogin = location == AppRoutes.login;

  return switch (auth) {
    AuthChecking() => onSplash ? null : AppRoutes.splash,
    Unauthenticated() || Authenticating() => onLogin ? null : AppRoutes.login,
    Authenticated() => onSplash || onLogin ? AppRoutes.dashboard : null,
  };
}
