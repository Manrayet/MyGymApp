/// Small date helpers (no `intl` dependency; UI strings are English).
abstract final class AppDates {
  static const Map<String, (List<String>, List<String>)> _names = {
    'en': (
      ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
      ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
    ),
    'it': (
      ['gennaio', 'febbraio', 'marzo', 'aprile', 'maggio', 'giugno', 'luglio', 'agosto', 'settembre', 'ottobre', 'novembre', 'dicembre'],
      ['lunedì', 'martedì', 'mercoledì', 'giovedì', 'venerdì', 'sabato', 'domenica'],
    ),
    'es': (
      ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'],
      ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'],
    ),
    'fr': (
      ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'],
      ['lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'],
    ),
    'de': (
      ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'],
      ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag'],
    ),
  };

  static String _language = 'en';

  /// Language used by code without a BuildContext.
  static String get language => _language;

  /// Set by the app widget from the active locale.
  static void useLanguage(String code) =>
      _language = _names.containsKey(code) ? code : 'en';

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Whole calendar days from [from] to [to] (DST-safe).
  static int daysBetween(DateTime from, DateTime to) => DateTime.utc(to.year, to.month, to.day)
      .difference(DateTime.utc(from.year, from.month, from.day))
      .inDays;

  static DateTime addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  /// Adds [months] keeping the day, clamped to the last day of the target month.
  static DateTime addMonths(DateTime d, int months) {
    final total = d.month - 1 + months;
    final year = d.year + (total / 12).floor();
    final month = total % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, d.day > lastDay ? lastDay : d.day);
  }

  static String monthName(int month) => _names[_language]!.$1[month - 1];
  static String monthShort(int month) => monthName(month).substring(0, 3);
  static String weekdayName(int weekday) => _names[_language]!.$2[weekday - 1];
  static String weekdayShort(int weekday) => weekdayName(weekday).substring(0, 3);

  /// "26 September"
  static String dayMonth(DateTime d) => '${d.day} ${monthName(d.month)}';

  /// "Saturday, 26 September 2026"
  static String full(DateTime d) =>
      '${weekdayName(d.weekday)}, ${d.day} ${monthName(d.month)} ${d.year}';

  /// "Sat 26 Sep"
  static String short(DateTime d) =>
      '${weekdayShort(d.weekday)} ${d.day} ${monthShort(d.month)}';
}
