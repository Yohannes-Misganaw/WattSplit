library;

const List<String> _ones = <String>[
  '', '፩', '፪', '፫', '፬', '፭', '፮', '፯', '፰', '፱',
];
const List<String> _tens = <String>[
  '', '፲', '፳', '፴', '፵', '፶', '፷', '፸', '፹', '፺',
];

String _separator(int power) {
  final String era = '፼' * (power ~/ 2);
  final String hundred = power.isOdd ? '፻' : '';
  return '$era$hundred';
}

String toGeezNumeral(int number) {
  if (number <= 0) return number.toString();

  String s = number.toString();
  if (s.length.isOdd) s = '0$s';

  final List<int> groups = <int>[];
  for (int i = 0; i < s.length; i += 2) {
    groups.add(int.parse(s.substring(i, i + 2)));
  }

  final int n = groups.length;
  final StringBuffer out = StringBuffer();
  for (int i = 0; i < n; i++) {
    final int group = groups[i];
    final int power = n - 1 - i;
    if (group == 0) continue;
    final String glyphs = '${_tens[group ~/ 10]}${_ones[group % 10]}';
    if (power == 0) {
      out.write(glyphs);
    } else if (group == 1) {
      out.write(_separator(power));
    } else {
      out.write('$glyphs${_separator(power)}');
    }
  }
  return out.toString();
}
