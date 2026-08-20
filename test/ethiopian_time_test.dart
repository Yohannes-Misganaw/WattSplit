import 'package:flutter_test/flutter_test.dart';
import 'package:watt_split/utils/ethiopian_time.dart';

void main() {
  group('EthiopianTime.fromDateTime', () {
    EthiopianTime at(int hour, [int minute = 0]) =>
        EthiopianTime.fromDateTime(DateTime(2025, 1, 1, hour, minute));

    test('dawn 6:00 → 12 morning', () {
      final t = at(6);
      expect(t.hour12, 12);
      expect(t.part, EtDayPart.morning);
      expect(t.partAmharic, 'ጠዋት');
    });

    test('7:00 → 1 morning', () {
      expect(at(7).hour12, 1);
      expect(at(7).part, EtDayPart.morning);
    });

    test('noon 12:00 → 6 afternoon', () {
      final t = at(12);
      expect(t.hour12, 6);
      expect(t.part, EtDayPart.afternoon);
    });

    test('1 PM (13:00) → 7 afternoon', () {
      expect(at(13).hour12, 7);
    });

    test('6 PM (18:00) → 12 evening', () {
      final t = at(18);
      expect(t.hour12, 12);
      expect(t.part, EtDayPart.evening);
    });

    test('midnight 0:00 → 6 night', () {
      final t = at(0);
      expect(t.hour12, 6);
      expect(t.part, EtDayPart.night);
      expect(t.partAmharic, 'ለሊት');
    });

    test('2 AM → 8 night', () {
      expect(at(2).hour12, 8);
      expect(at(2).part, EtDayPart.night);
    });

    test('keeps minutes', () {
      expect(at(7, 30).minute, 30);
    });
  });
}
