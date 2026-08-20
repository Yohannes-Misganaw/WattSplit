import 'package:flutter_test/flutter_test.dart';
import 'package:watt_split/utils/geez_numerals.dart';

void main() {
  group('toGeezNumeral', () {
    test('single digits and tens', () {
      expect(toGeezNumeral(1), '፩');
      expect(toGeezNumeral(9), '፱');
      expect(toGeezNumeral(10), '፲');
      expect(toGeezNumeral(11), '፲፩');
      expect(toGeezNumeral(26), '፳፮');
      expect(toGeezNumeral(30), '፴');
    });

    test('hundreds drop the leading ፩', () {
      expect(toGeezNumeral(100), '፻');
      expect(toGeezNumeral(123), '፻፳፫');
      expect(toGeezNumeral(200), '፪፻');
    });

    test('years', () {
      expect(toGeezNumeral(2000), '፳፻');
      expect(toGeezNumeral(2018), '፳፻፲፰');
      expect(toGeezNumeral(2025), '፳፻፳፭');
    });

    test('ten-thousands', () {
      expect(toGeezNumeral(10000), '፼');
    });

    test('non-positive falls back to Western digits', () {
      expect(toGeezNumeral(0), '0');
      expect(toGeezNumeral(-5), '-5');
    });
  });
}
