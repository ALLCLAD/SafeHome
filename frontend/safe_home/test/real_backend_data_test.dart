import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/features/dashboard/data/models/device_model.dart';
import 'package:safe_home/features/dashboard/domain/entities/device.dart';
import 'package:safe_home/features/surveillance/data/models/alert_model.dart';

import 'helpers/auth_fakes.dart';
import 'helpers/feature_fakes.dart';
import 'helpers/test_app.dart';

/// Extraits réels de https://safehome-l5c9.onrender.com/api (15/12/2026),
/// y compris des états incohérents (thermostat avec un état de lampe).
const _devicesJson = '''[
 {"id":9,"name":"Détecteur de Mouvement Chambre","zone":"CHAMBRE","type":"PIR","stateValue":"{\\"motion\\": false}","isOnline":true,"lastUpdated":"2026-10-30T17:17:35.173012"},
 {"id":7,"name":"Lumière Chambre","zone":"CHAMBRE","type":"LIGHT","stateValue":"{\\"state\\":\\"OFF\\",\\"brightness\\":100}","isOnline":true,"lastUpdated":"2026-11-04T08:20:46.605918"},
 {"id":4,"name":"Lumière Cuisine","zone":"CUISINE","type":"LIGHT","stateValue":"{\\"state\\": \\"OFF\\"}","isOnline":true,"lastUpdated":"2026-11-04T22:00:00.226122"},
 {"id":2,"name":"Thermostat Salon","zone":"SALON","type":"THERMOSTAT","stateValue":"{\\"state\\":\\"ON\\",\\"brightness\\":90}","isOnline":true,"lastUpdated":"2026-11-01T00:42:11.990255"},
 {"id":8,"name":"Volet Roulant Chambre","zone":"CHAMBRE","type":"SHUTTER","stateValue":"{\\"position\\": 100}","isOnline":true,"lastUpdated":"2026-11-08T05:08:40.176472"},
 {"id":5,"name":"Détecteur de Fumée Cuisine","zone":"CUISINE","type":"SMOKE_SENSOR","stateValue":"{\\"alert\\":false,\\"ppm\\":25}","isOnline":true,"lastUpdated":"2026-11-08T05:09:31.755405"},
 {"id":10,"name":"Porte de Garage","zone":"GARAGE","type":"LOCK","stateValue":"{\\"state\\": \\"LOCKED\\"}","isOnline":true,"lastUpdated":"2026-11-08T22:00:00.304776"},
 {"id":13,"name":"Serrure Porte d'Entrée","zone":"SALON","type":"LOCK","stateValue":"{\\"state\\": \\"LOCKED\\"}","isOnline":true,"lastUpdated":"2026-11-08T22:00:00.347197"},
 {"id":1,"name":"Lumière Salon","zone":"SALON","type":"LIGHT","stateValue":"{\\"state\\": \\"OFF\\"}","isOnline":true,"lastUpdated":"2026-11-20T22:00:00.089055"},
 {"id":6,"name":"Capteur Fuite d'Eau Cuisine","zone":"CUISINE","type":"WATER_LEAK","stateValue":"{\\"leak_detected\\":false}","isOnline":true,"lastUpdated":"2026-11-04T08:20:13.879338"}
]''';

const _alertsJson = '''[
 {"id":6,"zone":"CUISINE","severity":"CRITICAL","message":"Fumée détectée : Détecteur de Fumée Cuisine","timestamp":"2026-11-08T05:08:39.37731","isResolved":false},
 {"id":2,"zone":"SALON","severity":"INFO","message":"critical","timestamp":"2026-11-01T01:24:23.257092","isResolved":false}
]''';

List<Map<String, dynamic>> _decode(String json) =>
    (jsonDecode(json) as List).cast<Map<String, dynamic>>();

void main() {
  final devices = [
    for (final json in _decode(_devicesJson)) ?DeviceModel.fromJson(json),
  ];
  final alerts = [
    for (final json in _decode(_alertsJson)) AlertModel.fromJson(json),
  ];

  test('tous les équipements réels sont décodés', () {
    expect(devices, hasLength(10));
    final thermostat = devices.firstWhere((d) => d.id == 2);
    expect(thermostat.type, DeviceType.thermostat);
    expect(thermostat.currentTemperature, isNull);
    expect(thermostat.targetTemperature, 21);
    expect(alerts, hasLength(2));
  });

  testWidgets('les écrans supportent les données réelles incohérentes', (
    tester,
  ) async {
    final repositories = TestRepositories(
      auth: FakeAuthRepository(restoredUser: testUser),
      devices: FakeDeviceRepository(devices: devices),
      security: FakeSecurityRepository(alerts: alerts),
    );
    await pumpSafeHomeApp(tester, repositories);
    expect(find.text('Lumière Salon'), findsOneWidget);

    final scrollable = find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Mode Confort'),
      200,
      scrollable: scrollable,
    );
    await tester.ensureVisible(find.text('Mode Confort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mode Confort'));
    await tester.pumpAndSettle();
    expect(find.text('CONSIGNE'), findsOneWidget);

    // Première commande : l'état est complété (consigne + mode).
    await tester.tap(find.byTooltip('Augmenter la consigne'));
    await tester.pumpAndSettle();
    final sent = repositories.devices.commands.single.state;
    expect(sent['target_temp'], 21.5);
    expect(sent['mode'], 'MANUAL');

    await tester.tap(find.text('Sécurité').last);
    await tester.pumpAndSettle();
    expect(find.text('2 alertes en cours'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
