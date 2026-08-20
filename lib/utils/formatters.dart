import 'package:intl/intl.dart';

import 'ethiopian_date.dart';
import 'ethiopian_time.dart';
import 'geez_numerals.dart';

class Fmt {
  Fmt._();

  static bool amharic = false;
  static bool geez = false;

  static final NumberFormat _money = NumberFormat('#,##0.00');
  static final NumberFormat _kwh = NumberFormat('#,##0.0');
  static final NumberFormat _meter = NumberFormat('#,##0.###');
  static final DateFormat _greg = DateFormat('EEE, dd MMM yyyy');
  static final DateFormat _gregShort = DateFormat('dd MMM yyyy');

  static String _int(int v) => geez ? toGeezNumeral(v) : v.toString();

  static String money(num? v) =>
      v == null ? '—' : '${_money.format(v)} ${amharic ? 'ብር' : 'ETB'}';

  static String kwh(num? v) => v == null ? '—' : '${_kwh.format(v)} kWh';

  static String meter(num? v) => v == null ? '—' : _meter.format(v);

  static String percent(num? v) => v == null ? '—' : '${v.toStringAsFixed(1)}%';

  static String date(DateTime? d) =>
      d == null ? '—' : (amharic ? ethShort(d) : gregShort(d));

  static String dateAlt(DateTime? d) =>
      d == null ? '—' : (amharic ? gregShort(d) : ethShort(d));

  static String weekday(DateTime d) =>
      amharic ? ethiopianWeekdaysAm[d.weekday % 7] : weekdaysEn[d.weekday % 7];

  static String ethShort(DateTime? d) {
    if (d == null) return '—';
    final EthiopianDate e = EthiopianDate.fromGregorian(d);
    return amharic
        ? '${e.monthNameAm} ${_int(e.day)}, ${_int(e.year)}'
        : '${e.monthName} ${e.day}, ${e.year}';
  }

  static String ethFull(DateTime d) {
    final EthiopianDate e = EthiopianDate.fromGregorian(d);
    if (amharic) {
      return '${ethiopianWeekdaysAm[d.weekday % 7]} · '
          '${e.monthNameAm} ${_int(e.day)} ቀን ${_int(e.year)} ዓ.ም';
    }
    return '${weekdaysEn[d.weekday % 7]} · ${e.monthName} ${e.day}, ${e.year} E.C.';
  }

  static String greg(DateTime? d) => d == null ? '—' : _greg.format(d);

  static String gregShort(DateTime? d) => d == null ? '—' : _gregShort.format(d);

  static String ethTime(DateTime d) {
    final EthiopianTime t = EthiopianTime.fromDateTime(d);
    final String mm = t.minute.toString().padLeft(2, '0');
    final String part = amharic ? t.partAmharic : t.partEnglish;
    return '${_int(t.hour12)}:$mm $part';
  }
}
