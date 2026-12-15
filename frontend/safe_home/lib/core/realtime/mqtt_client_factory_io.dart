import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import '../config/app_config.dart';

/// Client MQTT TCP (Android, iOS, bureau).
MqttClient createMqttClient(String clientId) =>
    MqttServerClient.withPort(AppConfig.mqttHost, clientId, AppConfig.mqttPort);
