import 'package:mqtt_client/mqtt_browser_client.dart';
import 'package:mqtt_client/mqtt_client.dart';

import '../config/app_config.dart';

/// Client MQTT WebSocket (navigateur).
MqttClient createMqttClient(String clientId) => MqttBrowserClient.withPort(
  AppConfig.mqttWebSocketUrl,
  clientId,
  AppConfig.mqttWebSocketPort,
);
