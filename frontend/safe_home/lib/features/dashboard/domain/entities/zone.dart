/// Pièces de la maison (`ZoneType` côté backend).
enum Zone {
  salon('SALON', 'Salon'),
  cuisine('CUISINE', 'Cuisine'),
  chambre('CHAMBRE', 'Chambre'),
  garage('GARAGE', 'Garage');

  const Zone(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static Zone? fromApi(String? value) {
    for (final zone in values) {
      if (zone.apiValue == value) return zone;
    }
    return null;
  }
}
