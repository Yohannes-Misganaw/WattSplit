class MeterSnapshot {
  MeterSnapshot({
    required this.id,
    required this.date,
    required this.mainMeter,
    required this.subMeter,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  final String id;

  final DateTime date;

  final double mainMeter;

  final double subMeter;

  final DateTime updatedAt;

  MeterSnapshot copyWith({
    DateTime? date,
    double? mainMeter,
    double? subMeter,
    DateTime? updatedAt,
  }) {
    return MeterSnapshot(
      id: id,
      date: date ?? this.date,
      mainMeter: mainMeter ?? this.mainMeter,
      subMeter: subMeter ?? this.subMeter,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'date': date.toIso8601String(),
        'mainMeter': mainMeter,
        'subMeter': subMeter,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MeterSnapshot.fromJson(Map<String, dynamic> json) {
    return MeterSnapshot(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      mainMeter: (json['mainMeter'] as num).toDouble(),
      subMeter: (json['subMeter'] as num).toDouble(),
      updatedAt: json['updatedAt'] == null
          ? DateTime.parse(json['date'] as String)
          : DateTime.parse(json['updatedAt'] as String),
    );
  }
}
