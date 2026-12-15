import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_colors.dart';
import 'core/feedback/app_messenger.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_notifier.dart';
import 'features/auth/presentation/providers/auth_state.dart';

class SafeHomeApp extends ConsumerStatefulWidget {
  const SafeHomeApp({super.key});

  @override
  ConsumerState<SafeHomeApp> createState() => _SafeHomeAppState();
}

class _SafeHomeAppState extends ConsumerState<SafeHomeApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  void _show(String message, {bool isError = false}) {
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    // Erreurs d'authentification (identifiants, réseau, session expirée)
    // affichées quel que soit l'écran courant.
    ref.listen(authNotifierProvider, (_, next) {
      final message = next is Unauthenticated ? next.errorMessage : null;
      if (message != null) _show(message);
    });

    // Retours des actions métier (commandes, scénarios, alertes…).
    ref.listen(appMessengerProvider, (_, message) {
      if (message != null) _show(message.text, isError: message.isError);
    });

    return MaterialApp.router(
      title: 'SafeHome',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      scaffoldMessengerKey: _messengerKey,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
