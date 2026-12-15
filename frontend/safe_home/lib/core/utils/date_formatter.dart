/// Formatage des dates en français, sans dépendance externe.
abstract final class DateFormatter {
  static String _two(int value) => value.toString().padLeft(2, '0');

  /// « 09:05 »
  static String time(DateTime date) =>
      '${_two(date.hour)}:${_two(date.minute)}';

  /// « 22h00 »
  static String compactTime(int hour, int minute) =>
      '${_two(hour)}h${_two(minute)}';

  /// « 10:14 », « Hier 22:00 » ou « 12/11 08:30 » selon l'ancienneté.
  static String relative(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final day = DateTime(date.year, date.month, date.day);
    final difference = today.difference(day).inDays;

    if (difference == 0) return time(date);
    if (difference == 1) return 'Hier ${time(date)}';
    return '${_two(date.day)}/${_two(date.month)} ${time(date)}';
  }

  static const _weekdays = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];

  static const _months = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];

  /// « Aujourd'hui », « Hier » ou « Lundi 14 décembre ».
  static String dayLabel(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final day = DateTime(date.year, date.month, date.day);
    final difference = today.difference(day).inDays;
    if (difference == 0) return 'Aujourd\'hui';
    if (difference == 1) return 'Hier';
    final label =
        '${_weekdays[date.weekday - 1]} ${date.day} ${_months[date.month - 1]}';
    return date.year == reference.year ? label : '$label ${date.year}';
  }

  /// « Lundi 14 décembre à 22:00 »
  static String full(DateTime date, {DateTime? now}) =>
      '${dayLabel(date, now: now)} à ${time(date)}';
}
