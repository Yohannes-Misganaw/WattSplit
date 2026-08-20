library;

enum EtDayPart { morning, afternoon, evening, night }

class EthiopianTime {
  const EthiopianTime({
    required this.hour12,
    required this.minute,
    required this.part,
  });

  final int hour12;
  final int minute;
  final EtDayPart part;

  factory EthiopianTime.fromDateTime(DateTime dt) {
    int h = (dt.hour - 6) % 12;
    if (h == 0) h = 12;

    final EtDayPart part;
    if (dt.hour >= 6 && dt.hour < 12) {
      part = EtDayPart.morning;
    } else if (dt.hour >= 12 && dt.hour < 18) {
      part = EtDayPart.afternoon;
    } else if (dt.hour >= 18) {
      part = EtDayPart.evening;
    } else {
      part = EtDayPart.night;
    }

    return EthiopianTime(hour12: h, minute: dt.minute, part: part);
  }

  String get partAmharic => switch (part) {
        EtDayPart.morning => 'ጠዋት',
        EtDayPart.afternoon => 'ከሰዓት',
        EtDayPart.evening => 'ማታ',
        EtDayPart.night => 'ለሊት',
      };

  String get partEnglish => switch (part) {
        EtDayPart.morning => 'morning',
        EtDayPart.afternoon => 'afternoon',
        EtDayPart.evening => 'evening',
        EtDayPart.night => 'night',
      };
}
