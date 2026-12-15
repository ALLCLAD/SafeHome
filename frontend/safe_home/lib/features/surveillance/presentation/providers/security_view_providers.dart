import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dashboard/presentation/providers/devices_notifier.dart';
import '../../domain/entities/security_summary.dart';
import 'alerts_notifier.dart';

/// Synthèse de sécurité, `null` tant que les alertes ne sont pas chargées.
final securitySummaryProvider = Provider<SecuritySummary?>((ref) {
  final alerts = ref.watch(alertsNotifierProvider).valueOrNull;
  if (alerts == null) return null;
  final devices = ref.watch(devicesNotifierProvider).valueOrNull ?? const [];
  return SecuritySummary.from(alerts: alerts, devices: devices);
});

/// Nombre d'alertes non résolues (pastille de la cloche).
final activeAlertCountProvider = Provider<int>((ref) {
  final alerts = ref.watch(alertsNotifierProvider).valueOrNull ?? const [];
  return alerts.where((alert) => alert.isActive).length;
});
