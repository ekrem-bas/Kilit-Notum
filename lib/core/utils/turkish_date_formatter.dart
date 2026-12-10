/// Tarih ve saatleri harici locale başlatmaya gerek kalmadan Türkçe biçimlendirir.
abstract final class TurkishDateFormatter {
  static const List<String> _months = [
    '',
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  static const List<String> _weekdays = [
    '',
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  /// Örnek çıktı: `"10 Aralık Perşembe"`
  static String formatEditorDate(DateTime date) {
    final month = _months[date.month];
    final weekday = _weekdays[date.weekday];
    return '${date.day} $month $weekday';
  }

  /// Örnek çıktı: `"Perşembe, 10 Aralık"`
  static String formatLockScreenDate(DateTime date) {
    final month = _months[date.month];
    final weekday = _weekdays[date.weekday];
    return '$weekday, ${date.day} $month';
  }

  /// Örnek çıktı: `"21:14"`
  static String formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
