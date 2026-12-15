import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/features/surveillance/domain/entities/alert.dart';
import 'package:safe_home/features/surveillance/domain/entities/security_summary.dart';

import '../../helpers/feature_fakes.dart';

Alert _alert(int id, AlertSeverity severity, {bool resolved = false}) => Alert(
  id: id,
  severity: severity,
  message: 'Alerte $id',
  timestamp: DateTime(2026, 12, 15),
  isResolved: resolved,
);

void main() {
  test('maison sécurisée sans alerte active', () {
    final summary = SecuritySummary.from(
      alerts: [_alert(1, AlertSeverity.critical, resolved: true)],
      devices: sampleDevices(),
    );
    expect(summary.isSecure, isTrue);
    expect(summary.activeSensors, 1);
  });

  test('compte les alertes actives et critiques', () {
    final summary = SecuritySummary.from(
      alerts: [
        _alert(1, AlertSeverity.critical),
        _alert(2, AlertSeverity.warning),
        _alert(3, AlertSeverity.critical, resolved: true),
      ],
      devices: const [],
    );
    expect(summary.isSecure, isFalse);
    expect(summary.activeAlerts, 2);
    expect(summary.criticalAlerts, 1);
  });
}
