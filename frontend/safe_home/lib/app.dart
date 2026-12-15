import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_colors.dart';
import 'core/feedback/app_messenger.dart';
import 'core/notifications/push_providers.dart';
import 'core/router/app_router.dart';
import 'core/router/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_notifier.dart';
import 'features/auth/presentation/providers/auth_state.dart';
import 'features/surveillance/presentation/providers/alerts_notifier.dart';

class SafeHomeApp extends ConsumerStatefulWidget {
  const SafeHomeApp({super.key});

  @override
  ConsumerState<SafeHomeApp> createState() => _SafeHomeAppState();
}

class _SafeHomeAppState extends ConsumerState<SafeHomeApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final List<StreamSubscription<void>> _pushSubscriptions = [];

  @override
  void initState() {
    super.initState();
    final push = ref.read(pushNotificationServiceProvider);
    _pushSubscriptions
      // Notification reçue app ouverte : recharger les alertes affiche la
      // bannière « nouvelle alerte ».
      ..add(
        push.messageReceived.listen(
          (_) =>
              ref.read(alertsNotifierProvider.notifier).refresh(silent: true),
        ),
      )
      // Notification touchée : ouverture de la liste des alertes.
      ..add(push.notificationOpened.listen((_) => _openAlerts()));
  }

  @override
  void dispose() {
    for (final subscription in _pushSubscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  void _openAlerts() => ref.read(appRouterProvider).go(AppRoutes.alerts);

  Future<void> _startPush() async {
    final push = ref.read(pushNotificationServiceProvider);
    await push.start();
    if (mounted && push.takeOpenedFromLaunch()) _openAlerts();
  }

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
      if (next is Authenticated) _startPush();
      if (next is Unauthenticated) {
        _messengerKey.currentState?.clearMaterialBanners();
        final message = next.errorMessage;
        if (message != null) _show(message);
      }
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
