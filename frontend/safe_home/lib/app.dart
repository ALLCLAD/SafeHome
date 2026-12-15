import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_colors.dart';
import 'core/feedback/app_messenger.dart';
import 'core/notifications/notification_route.dart';
import 'core/notifications/push_providers.dart';
import 'core/router/app_router.dart';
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
  final List<StreamSubscription<Object?>> _pushSubscriptions = [];

  /// Filet de sécurité : le splash natif ne doit jamais rester bloqué.
  Timer? _splashTimeout;

  @override
  void initState() {
    super.initState();
    // Le splash natif reste affiché tant que la session est en cours de
    // vérification (voir `main.dart`).
    if (ref.read(authNotifierProvider) is AuthChecking) {
      _splashTimeout = Timer(const Duration(seconds: 6), _removeSplash);
    } else {
      _removeSplash();
    }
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
      // Notification touchée : ouverture de l'écran correspondant.
      ..add(push.notificationOpened.listen(_openNotification));
  }

  @override
  void dispose() {
    _splashTimeout?.cancel();
    for (final subscription in _pushSubscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  void _removeSplash() {
    _splashTimeout?.cancel();
    _splashTimeout = null;
    FlutterNativeSplash.remove();
  }

  void _openNotification(Map<String, dynamic> data) =>
      ref.read(appRouterProvider).go(routeForNotification(data));

  Future<void> _startPush() async {
    final push = ref.read(pushNotificationServiceProvider);
    await push.start();
    final launchData = push.takeLaunchData();
    if (mounted && launchData != null) _openNotification(launchData);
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
    ref.listen(authNotifierProvider, (previous, next) {
      if (previous is AuthChecking && next is! AuthChecking) _removeSplash();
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
