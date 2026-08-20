library;

class EeuParseResult {
  const EeuParseResult({
    this.gregorianPeriod,
    this.ethiopianPeriod,
    this.meterReading,
    this.consumption,
    this.amount,
  });

  final String? gregorianPeriod;

  final String? ethiopianPeriod;

  final double? meterReading;

  final double? consumption;

  final double? amount;

  bool get isComplete =>
      meterReading != null && consumption != null && amount != null;

  List<String> get missingFields => <String>[
        if (meterReading == null) 'Meter reading',
        if (consumption == null) 'Consumption',
        if (amount == null) 'Bill amount',
      ];

  @override
  String toString() =>
      'EeuParseResult(period: $gregorianPeriod / $ethiopianPeriod, '
      'meter: $meterReading, consumption: $consumption, amount: $amount)';
}

class EeuParser {
  EeuParser._();

  static const String _num = r'([\d,]+(?:\.\d+)?)';

  static final RegExp _meterReadingRe = RegExp(
    r'Meter\s*Reading\s*\(?\s*KWH\s*\)?\s*[-:]?\s*' + _num,
    caseSensitive: false,
  );

  static final RegExp _consumptionRe = RegExp(
    r'Consumption\s*[-:]?\s*' + _num + r'\s*KWH',
    caseSensitive: false,
  );

  static final RegExp _amountRe = RegExp(
    r'amount\s*of\s*' + _num + r'\s*Birr',
    caseSensitive: false,
  );

  static final RegExp _periodRe = RegExp(
    r'for\s+([A-Za-z]{3,}\s*[-/]\s*\d{4})\s*\(\s*([A-Za-z]+\s+\d{4})\s*\)',
    caseSensitive: false,
  );

  static final RegExp _gregOnlyRe = RegExp(
    r'for\s+([A-Za-z]{3,}\s*[-/]\s*\d{4})',
    caseSensitive: false,
  );
  static final RegExp _ethOnlyRe = RegExp(
    r'\(\s*([A-Za-z]+\s+\d{4})\s*\)',
    caseSensitive: false,
  );

  static EeuParseResult parse(String sms) {
    final String text = sms.trim();
    if (text.isEmpty) return const EeuParseResult();

    String? greg;
    String? eth;
    final RegExpMatch? period = _periodRe.firstMatch(text);
    if (period != null) {
      greg = _clean(period.group(1));
      eth = _clean(period.group(2));
    } else {
      greg = _clean(_gregOnlyRe.firstMatch(text)?.group(1));
      eth = _clean(_ethOnlyRe.firstMatch(text)?.group(1));
    }

    return EeuParseResult(
      gregorianPeriod: greg,
      ethiopianPeriod: eth,
      meterReading: _parseNum(_meterReadingRe.firstMatch(text)?.group(1)),
      consumption: _parseNum(_consumptionRe.firstMatch(text)?.group(1)),
      amount: _parseNum(_amountRe.firstMatch(text)?.group(1)),
    );
  }

  static String? _clean(String? raw) {
    if (raw == null) return null;
    return raw.replaceAll(RegExp(r'\s+'), ' ').trim().toUpperCase();
  }

  static double? _parseNum(String? raw) {
    if (raw == null) return null;
    return double.tryParse(raw.replaceAll(',', ''));
  }
}
