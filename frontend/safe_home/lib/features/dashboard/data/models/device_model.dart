import 'dart:convert';

import '../../domain/entities/device.dart';
import '../../domain/entities/zone.dart';

/// Conversion du DTO `DeviceResponse` : `stateValue` est une chaîne JSON.
abstract final class DeviceModel {
  /// Renvoie `null` pour un type ou une pièce inconnus de l'application
  /// (équipement ignoré plutôt que de faire échouer tout l'écran).
  static Device? fromJson(Map<String, dynamic> json) {
    final zone = Zone.fromApi(json['zone'] as String?);
    final type = DeviceType.fromApi(json['type'] as String?);
    if (zone == null || type == null) return null;

    final lastUpdated = json['lastUpdated'] as String?;
    return Device(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? 'Équipement',
      zone: zone,
      type: type,
      state: decodeState(json['stateValue'] as String?),
      isOnline: (json['isOnline'] as bool?) ?? false,
      lastUpdated: lastUpdated == null ? null : DateTime.tryParse(lastUpdated),
    );
  }

  static Map<String, Object?> decodeState(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      // Valeur brute non JSON (ex. "ON") : conservée telle quelle.
    }
    return {'state': raw.trim()};
  }

  static String encodeState(Map<String, Object?> state) => jsonEncode(state);
}
