import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/alert.dart';

/// Filtres de la liste des alertes.
enum AlertFilter {
  active('Actives'),
  all('Toutes'),
  critical('Critiques');

  const AlertFilter(this.label);

  final String label;

  bool accepts(Alert alert) => switch (this) {
    AlertFilter.active => alert.isActive,
    AlertFilter.all => true,
    AlertFilter.critical => alert.severity == AlertSeverity.critical,
  };
}

/// Filtre courant de l'écran des alertes (réinitialisé à sa fermeture).
final alertFilterProvider = StateProvider.autoDispose<AlertFilter>(
  (ref) => AlertFilter.active,
);
