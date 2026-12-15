import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/zone.dart';

/// Pièce sélectionnée dans les filtres de l'accueil (`null` = « Tous »).
class ZoneFilterNotifier extends Notifier<Zone?> {
  @override
  Zone? build() => null;

  void select(Zone? zone) => state = zone;
}

final zoneFilterProvider = NotifierProvider<ZoneFilterNotifier, Zone?>(
  ZoneFilterNotifier.new,
);
