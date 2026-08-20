import 'package:flutter_test/flutter_test.dart';
import 'package:watt_split/utils/ethiopian_date.dart';

void main() {
  group('EthiopianDate', () {
    test('Ethiopian New Year 2018 == 11 Sep 2025', () {
      final EthiopianDate d = EthiopianDate.fromGregorian(DateTime(2025, 9, 11));
      expect(d.year, 2018);
      expect(d.month, 1);
      expect(d.day, 1);
      expect(d.monthName, 'Meskerem');
    });

    test('21 Dec 2025 falls in Tahsas 2018', () {
      final EthiopianDate d = EthiopianDate.fromGregorian(DateTime(2025, 12, 21));
      expect(d.year, 2018);
      expect(d.month, 4);
    });

    test('round-trips across leap boundaries', () {
      final List<DateTime> dates = <DateTime>[
        DateTime(2024, 2, 29),
        DateTime(2025, 9, 10),
        DateTime(2025, 9, 11),
        DateTime(2025, 9, 12),
        DateTime(2026, 4, 9),
        DateTime(2023, 1, 1),
        DateTime(2027, 7, 15),
      ];
      for (final DateTime d in dates) {
        final DateTime back = EthiopianDate.fromGregorian(d).toGregorian();
        expect(back, DateTime(d.year, d.month, d.day), reason: '$d');
      }
    });

    test('reading window flag (days 24–30)', () {
      expect(const EthiopianDate(2018, 4, 26).isInReadingWindow, isTrue);
      expect(const EthiopianDate(2018, 4, 24).isInReadingWindow, isTrue);
      expect(const EthiopianDate(2018, 4, 30).isInReadingWindow, isTrue);
      expect(const EthiopianDate(2018, 4, 23).isInReadingWindow, isFalse);
      expect(const EthiopianDate(2018, 4, 10).isInReadingWindow, isFalse);
      expect(const EthiopianDate(2018, 13, 5).isInReadingWindow, isFalse);
    });
  });
}
