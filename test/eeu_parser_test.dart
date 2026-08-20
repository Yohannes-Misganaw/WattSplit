import 'package:flutter_test/flutter_test.dart';
import 'package:watt_split/services/eeu_parser.dart';

void main() {
  group('EeuParser', () {
    test('parses example 1 (DEC-2025 / TAHISAS 2018)', () {
      const String sms =
          'Your electricity bill for DEC-2025(TAHISAS 2018) with the Meter '
          'Reading(KWH)-96912.000and Consumption-640.000KWH has been generated '
          'with amount of 3833.15 Birr';
      final EeuParseResult r = EeuParser.parse(sms);
      expect(r.isComplete, isTrue);
      expect(r.meterReading, closeTo(96912, 0.001));
      expect(r.consumption, closeTo(640, 0.001));
      expect(r.amount, closeTo(3833.15, 0.001));
      expect(r.gregorianPeriod, 'DEC-2025');
      expect(r.ethiopianPeriod, 'TAHISAS 2018');
    });

    test('parses example 2 (APR-2026 / MEGABIT 2018)', () {
      const String sms =
          'Your electricity bill for APR-2026(MEGABIT 2018) with the Meter '
          'Reading(KWH)-98755.000and Consumption-619.000KWH has been generated '
          'with amount of 4012.17 Birr';
      final EeuParseResult r = EeuParser.parse(sms);
      expect(r.meterReading, closeTo(98755, 0.001));
      expect(r.consumption, closeTo(619, 0.001));
      expect(r.amount, closeTo(4012.17, 0.001));
      expect(r.gregorianPeriod, 'APR-2026');
      expect(r.ethiopianPeriod, 'MEGABIT 2018');
    });

    test('tolerates messy spacing, casing and thousands separators', () {
      const String sms =
          'meter reading (kwh) : 1,02,755.5 and consumption - 1,000.000 kwh '
          'blah amount of 6,500.00 birr';
      final EeuParseResult r = EeuParser.parse(sms);
      expect(r.meterReading, closeTo(102755.5, 0.001));
      expect(r.consumption, closeTo(1000, 0.001));
      expect(r.amount, closeTo(6500, 0.001));
    });

    test('reports missing fields on unrelated text', () {
      final EeuParseResult r = EeuParser.parse('hello world');
      expect(r.isComplete, isFalse);
      expect(r.missingFields.length, 3);
    });

    test('empty input returns empty result', () {
      final EeuParseResult r = EeuParser.parse('   ');
      expect(r.isComplete, isFalse);
      expect(r.meterReading, isNull);
    });
  });
}
