import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/features/dashboard/data/models/device_model.dart';
import 'package:safe_home/features/dashboard/domain/entities/device.dart';
import 'package:safe_home/features/dashboard/domain/entities/device_command.dart';
import 'package:safe_home/features/dashboard/domain/entities/home_summary.dart';

import '../../helpers/feature_fakes.dart';

void main() {
  final devices = sampleDevices();
  Device byId(int id) => devices.firstWhere((d) => d.id == id);

  group('DeviceCommand', () {
    test('allumer conserve la luminosité (état complet renvoyé)', () {
      final light = byId(3);
      expect(DeviceCommand.power(on: true).applyTo(light), {
        'state': 'ON',
        'brightness': 100,
      });
    });

    test('luminosité à 0 éteint la lampe', () {
      expect(DeviceCommand.brightness(0).changes, {
        'brightness': 0,
        'state': 'OFF',
      });
    });

    test('consigne bornée et arrondie au demi-degré, mode manuel', () {
      expect(DeviceCommand.targetTemperature(21.3).changes, {
        'target_temp': 21.5,
        'mode': 'MANUAL',
      });
      expect(
        DeviceCommand.targetTemperature(50).changes['target_temp'],
        Device.maxTemperature,
      );
    });

    test('Éco / Confort : consigne préréglée en mode manuel (contrat '
        'maquette), Auto : mode seul', () {
      expect(DeviceCommand.thermostatMode(ThermostatMode.eco).changes, {
        'mode': 'MANUAL',
        'target_temp': 19.0,
      });
      expect(DeviceCommand.thermostatMode(ThermostatMode.auto).changes, {
        'mode': 'AUTO',
      });
    });

    test('mode affiché déduit du mode et de la consigne', () {
      expect(ThermostatMode.fromState('AUTO', 19), ThermostatMode.auto);
      expect(ThermostatMode.fromState('MANUAL', 19), ThermostatMode.eco);
      expect(ThermostatMode.fromState('MANUAL', 21), ThermostatMode.comfort);
      expect(ThermostatMode.fromState('MANUAL', 22.5), ThermostatMode.manual);
      expect(ThermostatMode.fromState('ECO', 23), ThermostatMode.eco);
    });

    test('porte de garage : ouverture réelle (contrat maquette)', () {
      final garage = byId(5);
      expect(garage.isOpen, isFalse);
      expect(DeviceCommand.garageDoor(open: true).applyTo(garage), {
        'state': 'OPEN',
        'open': true,
      });
      // État renvoyé par la maquette après ouverture.
      final opened = garage.copyWith(
        state: const {'state': 'UNLOCKED', 'open': true},
      );
      expect(opened.isOpen, isTrue);
      expect(opened.isLocked, isFalse);
      expect(opened.isActive, isTrue);
    });
  });

  group('Device', () {
    test('lecture typée de l\'état', () {
      expect(byId(1).isOn, isTrue);
      expect(byId(1).brightness, 80);
      expect(byId(2).isHeating, isTrue);
      expect(byId(4).shutterClosedPercent, 100);
      expect(byId(5).isGarageDoor, isTrue);
      expect(byId(5).isLocked, isTrue);
    });

    test('état non JSON conservé comme valeur brute', () {
      expect(DeviceModel.decodeState('ON'), {'state': 'ON'});
      expect(DeviceModel.decodeState(null), isEmpty);
    });

    test('type ou pièce inconnus ignorés', () {
      expect(
        DeviceModel.fromJson({
          'id': 9,
          'name': 'Caméra',
          'zone': 'SALON',
          'type': 'CAMERA',
          'stateValue': '{}',
          'isOnline': true,
        }),
        isNull,
      );
    });
  });

  test('HomeSummary agrège les équipements', () {
    final summary = HomeSummary.fromDevices(devices);
    // Lumière salon allumée + thermostat en marche.
    expect(summary.activeActuators, 2);
    expect(summary.averageTemperature, 20.5);
    expect(summary.onlineDevices, devices.length);
    expect(summary.allOnline, isTrue);
  });
}
