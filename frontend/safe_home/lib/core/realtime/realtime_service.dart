import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';

import '../config/app_config.dart';
import 'mqtt_client_factory.dart';
import 'realtime_event.dart';

/// État de la connexion temps réel.
enum RealtimeStatus { connecting, connected, offline }

/// Écoute en lecture seule les topics MQTT de la maison et les traduit en
/// [RealtimeEvent]. L'API REST reste la source de vérité : un évènement
/// signale seulement qu'il faut recharger les données concernées.
class RealtimeService {
  RealtimeService({required Dio dio}) : _dio = dio;

  final Dio _dio;
  final _events = StreamController<RealtimeEvent>.broadcast();
  final status = ValueNotifier<RealtimeStatus>(RealtimeStatus.offline);

  MqttClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _updates;
  String _prefix = AppConfig.mqttTopicPrefix;
  Timer? _retry;
  bool _disposed = false;

  Stream<RealtimeEvent> get events => _events.stream;

  Future<void> start() async {
    _prefix = await _fetchTopicPrefix();
    await _connect();
  }

  /// Le backend annonce son préfixe de topics : il fait foi.
  Future<String> _fetchTopicPrefix() async {
    try {
      final response = await _dio.get<dynamic>('/health');
      final data = response.data;
      if (data is Map && data['mqttTopicPrefix'] is String) {
        return data['mqttTopicPrefix'] as String;
      }
    } on Object {
      // Préfixe par défaut.
    }
    return AppConfig.mqttTopicPrefix;
  }

  Future<void> _connect() async {
    if (_disposed) return;
    status.value = RealtimeStatus.connecting;

    final clientId =
        'safehome_app_${Random().nextInt(1 << 32).toRadixString(16)}';
    final client = createMqttClient(clientId)
      ..keepAlivePeriod = 30
      ..autoReconnect = true
      ..resubscribeOnAutoReconnect = true
      ..logging(on: false)
      ..connectionMessage = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .startClean()
      ..onConnected = _markConnected
      ..onAutoReconnect = _markConnecting
      ..onAutoReconnected = _markConnected;
    _client = client;

    try {
      await client.connect();
    } on Object {
      client.disconnect();
      _scheduleRetry();
      return;
    }
    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      _scheduleRetry();
      return;
    }

    status.value = RealtimeStatus.connected;
    client.subscribe('$_prefix/home/#', MqttQos.atMostOnce);
    _updates = client.updates?.listen((messages) {
      for (final message in messages) {
        final event = RealtimeEvent.fromTopic(message.topic, _prefix);
        if (event != null && !_events.isClosed) _events.add(event);
      }
    });
  }

  void _markConnected() => status.value = RealtimeStatus.connected;
  void _markConnecting() => status.value = RealtimeStatus.connecting;

  /// Échec de la première connexion (réseau absent) : nouvelle tentative.
  void _scheduleRetry() {
    status.value = RealtimeStatus.offline;
    if (_disposed) return;
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 15), () async {
      await _updates?.cancel();
      _client?.disconnect();
      await _connect();
    });
  }

  Future<void> dispose() async {
    _disposed = true;
    _retry?.cancel();
    await _updates?.cancel();
    _client?.disconnect();
    await _events.close();
    status.dispose();
  }
}
