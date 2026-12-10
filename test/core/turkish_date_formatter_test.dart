import 'package:flutter_test/flutter_test.dart';
import 'package:kilit_notum/core/utils/turkish_date_formatter.dart';

void main() {
  group('TurkishDateFormatter', () {
    test('formatEditorDate returns day, Turkish month, and weekday', () {
      final date = DateTime(2026, 12, 10, 21, 14);
      expect(TurkishDateFormatter.formatEditorDate(date), '10 Aralık Perşembe');
    });

    test('formatLockScreenDate returns Turkish weekday, day, and month', () {
      final date = DateTime(2026, 12, 10, 21, 14);
      expect(
        TurkishDateFormatter.formatLockScreenDate(date),
        'Perşembe, 10 Aralık',
      );
    });

    test('formatTime pads single-digit hours and minutes with zero', () {
      final morning = DateTime(2026, 1, 5, 8, 5);
      expect(TurkishDateFormatter.formatTime(morning), '08:05');
    });
  });
}
