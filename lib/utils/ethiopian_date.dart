library;

const int _jdEpochOffsetAmeteMihret = 1723856;

const List<String> ethiopianMonthNames = <String>[
  '',
  'Meskerem',
  'Tikimt',
  'Hidar',
  'Tahsas',
  'Tir',
  'Yekatit',
  'Megabit',
  'Miyazia',
  'Ginbot',
  'Sene',
  'Hamle',
  'Nehase',
  'Pagume',
];

const List<String> ethiopianMonthNamesAm = <String>[
  '',
  'መስከረም',
  'ጥቅምት',
  'ኅዳር',
  'ታኅሣሥ',
  'ጥር',
  'የካቲት',
  'መጋቢት',
  'ሚያዝያ',
  'ግንቦት',
  'ሰኔ',
  'ሐምሌ',
  'ነሐሴ',
  'ጳጉሜን',
];

const List<String> ethiopianWeekdaysAm = <String>[
  'እሑድ',
  'ሰኞ',
  'ማክሰኞ',
  'ረቡዕ',
  'ሐሙስ',
  'ዓርብ',
  'ቅዳሜ',
];

const List<String> weekdaysEn = <String>[
  'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat',
];

int gregorianToJdn(int year, int month, int day) {
  final int a = (14 - month) ~/ 12;
  final int y = year + 4800 - a;
  final int m = month + 12 * a - 3;
  return day +
      (153 * m + 2) ~/ 5 +
      365 * y +
      y ~/ 4 -
      y ~/ 100 +
      y ~/ 400 -
      32045;
}

DateTime jdnToGregorian(int jdn) {
  final int a = jdn + 32044;
  final int b = (4 * a + 3) ~/ 146097;
  final int c = a - (146097 * b) ~/ 4;
  final int d = (4 * c + 3) ~/ 1461;
  final int e = c - (1461 * d) ~/ 4;
  final int m = (5 * e + 2) ~/ 153;
  final int day = e - (153 * m + 2) ~/ 5 + 1;
  final int month = m + 3 - 12 * (m ~/ 10);
  final int year = 100 * b + d - 4800 + (m ~/ 10);
  return DateTime(year, month, day);
}

int ethiopianToJdn(int year, int month, int day) {
  return _jdEpochOffsetAmeteMihret +
      365 * year +
      year ~/ 4 +
      30 * (month - 1) +
      (day - 1);
}

class EthiopianDate {
  const EthiopianDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  factory EthiopianDate.fromGregorian(DateTime date) {
    final int jdn = gregorianToJdn(date.year, date.month, date.day);
    final int delta = jdn - _jdEpochOffsetAmeteMihret;
    final int r = delta % 1461;
    final int n = (r % 365) + 365 * (r ~/ 1460);
    final int year = 4 * (delta ~/ 1461) + (r ~/ 365) - (r ~/ 1460);
    final int month = (n ~/ 30) + 1;
    final int day = (n % 30) + 1;
    return EthiopianDate(year, month, day);
  }

  DateTime toGregorian() => jdnToGregorian(ethiopianToJdn(year, month, day));

  String get monthName =>
      (month >= 1 && month <= 13) ? ethiopianMonthNames[month] : 'Month $month';

  String get monthNameAm =>
      (month >= 1 && month <= 13) ? ethiopianMonthNamesAm[month] : 'ወር $month';

  bool get isLeapYear => year % 4 == 3;

  int get daysInMonth => month == 13 ? (isLeapYear ? 6 : 5) : 30;

  static int daysIn(int year, int month) =>
      month == 13 ? (year % 4 == 3 ? 6 : 5) : 30;

  bool get isInReadingWindow => month <= 12 && day >= 24 && day <= 30;

  String format() => '$monthName $day, $year';

  String formatShort() => '$day $monthName $year';

  @override
  String toString() => format();

  @override
  bool operator ==(Object other) =>
      other is EthiopianDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}
