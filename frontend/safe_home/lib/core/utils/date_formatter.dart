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
}
