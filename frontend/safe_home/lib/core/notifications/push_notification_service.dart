import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// État des notifications push sur cet appareil.
enum PushStatus {
  /// Firebase non configuré (google-services.json absent) ou plateforme
  /// non prise en charge.
  unavailable,

  /// L'utilisateur a refusé l'autorisation d'afficher des notifications.
  denied,

  enabled,
}

/// Notifications push Firebase Cloud Messaging des alertes.
///
/// Le backend envoie une notification à chaque nouvelle alerte ; cette classe
/// obtient le jeton FCM de l'appareil, l'enregistre auprès de l'API et
/// signale les notifications reçues ou ouvertes.
class PushNotificationService {
  PushNotificationService({required Dio dio}) : _dio = dio;

  /// Canal Android des alertes (même identifiant côté backend).
  static const String channelId = 'safehome_alerts';

  final Dio _dio;
  final status = ValueNotifier<PushStatus>(PushStatus.unavailable);
  final _received = StreamController<void>.broadcast();
  final _opened = StreamController<void>.broadcast();
  final List<StreamSubscription<Object?>> _subscriptions = [];

  String? _token;
  bool _started = false;
  bool _openedFromLaunch = false;

  /// Notification reçue pendant que l'application est ouverte.
  Stream<void> get messageReceived => _received.stream;

  /// Notification touchée alors que l'application était en arrière-plan.
  Stream<void> get notificationOpened => _opened.stream;

  /// Vrai une seule fois si l'application a été lancée depuis une notification.
  bool takeOpenedFromLaunch() {
    final value = _openedFromLaunch;
    _openedFromLaunch = false;
    return value;
  }

  static bool get _isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// À appeler une fois l'utilisateur connecté (l'API exige le jeton JWT).
  Future<void> start() async {
    if (_started || !_isSupported) return;
    _started = true;

    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    } on Object catch (error) {
      debugPrint(
        'Notifications push désactivées (Firebase non configuré) : $error',
      );
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        status.value = PushStatus.denied;
        return;
      }
      await _createAndroidChannel();

      _subscriptions
        ..add(FirebaseMessaging.onMessage.listen((_) => _received.add(null)))
        ..add(
          FirebaseMessaging.onMessageOpenedApp.listen((_) => _opened.add(null)),
        )
        // Jeton d'enregistrement FCM classique : c'est la cible attendue par
        // `sendEachForMulticast` de firebase-admin côté backend. La nouvelle
        // API register()/onRegistered renvoie un identifiant d'installation
        // destiné à l'envoi direct, non utilisé ici.
        // ignore: deprecated_member_use
        ..add(messaging.onTokenRefresh.listen(_register));
      _openedFromLaunch = await messaging.getInitialMessage() != null;

      // ignore: deprecated_member_use
      await _register(await messaging.getToken());
      status.value = PushStatus.enabled;
    } on Object catch (error) {
      debugPrint('Notifications push indisponibles : $error');
    }
  }

  /// Canal « Alertes de sécurité » en importance haute (bannière + son).
  Future<void> _createAndroidChannel() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    await FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            'Alertes de sécurité',
            description: 'Fumée, fuite d\'eau, intrusion, bouton d\'urgence',
            importance: Importance.high,
          ),
        );
  }

  Future<void> _register(String? token) async {
    if (token == null) return;
    _token = token;
    try {
      await _dio.post<dynamic>(
        '/notifications/tokens',
        data: {'token': token, 'platform': defaultTargetPlatform.name},
      );
    } on Object catch (error) {
      // Backend pas encore à jour : nouvel essai au prochain démarrage.
      debugPrint('Enregistrement du jeton push impossible : $error');
    }
  }

  /// Désabonne l'appareil (déconnexion) ; sans effet si push inactif.
  Future<void> unregister() async {
    final token = _token;
    if (token == null) return;
    try {
      await _dio.delete<dynamic>(
        '/notifications/tokens',
        data: {'token': token, 'platform': defaultTargetPlatform.name},
      );
    } on Object {
      // Le jeton expirera côté Firebase.
    }
    _token = null;
    _started = false;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _received.close();
    await _opened.close();
    status.dispose();
  }
}
