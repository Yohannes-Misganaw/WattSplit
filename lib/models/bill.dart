class Bill {
  Bill({
    required this.id,
    required this.createdAt,
    this.gregorianPeriod,
    this.ethiopianPeriod,
    required this.eeuMeterReading,
    required this.eeuConsumption,
    required this.totalAmount,
    this.matchedDate,
    this.matchedMainMeter,
    this.matchedSubMeter,
    this.matchDiff,
    this.baselineDate,
    this.baselineSubMeter,
    this.tenantUsage,
    this.tenantSharePercent,
    this.tenantBillShare,
    this.remainingBalance,
    this.warnings = const <String>[],
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  final String id;
  final DateTime createdAt;

  final DateTime updatedAt;

  final String? gregorianPeriod;
  final String? ethiopianPeriod;
  final double eeuMeterReading;
  final double eeuConsumption;
  final double totalAmount;

  final DateTime? matchedDate;
  final double? matchedMainMeter;
  final double? matchedSubMeter;
  final double? matchDiff;

  final DateTime? baselineDate;
  final double? baselineSubMeter;

  final double? tenantUsage;
  final double? tenantSharePercent;
  final double? tenantBillShare;
  final double? remainingBalance;

  final List<String> warnings;

  bool get isComplete => tenantBillShare != null;

  String get periodLabel {
    if (gregorianPeriod != null && ethiopianPeriod != null) {
      return '$gregorianPeriod  ·  $ethiopianPeriod';
    }
    return gregorianPeriod ?? ethiopianPeriod ?? 'Untitled cycle';
  }

  Bill copyWith({List<String>? warnings, DateTime? updatedAt}) {
    return Bill(
      id: id,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      gregorianPeriod: gregorianPeriod,
      ethiopianPeriod: ethiopianPeriod,
      eeuMeterReading: eeuMeterReading,
      eeuConsumption: eeuConsumption,
      totalAmount: totalAmount,
      matchedDate: matchedDate,
      matchedMainMeter: matchedMainMeter,
      matchedSubMeter: matchedSubMeter,
      matchDiff: matchDiff,
      baselineDate: baselineDate,
      baselineSubMeter: baselineSubMeter,
      tenantUsage: tenantUsage,
      tenantSharePercent: tenantSharePercent,
      tenantBillShare: tenantBillShare,
      remainingBalance: remainingBalance,
      warnings: warnings ?? this.warnings,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'gregorianPeriod': gregorianPeriod,
        'ethiopianPeriod': ethiopianPeriod,
        'eeuMeterReading': eeuMeterReading,
        'eeuConsumption': eeuConsumption,
        'totalAmount': totalAmount,
        'matchedDate': matchedDate?.toIso8601String(),
        'matchedMainMeter': matchedMainMeter,
        'matchedSubMeter': matchedSubMeter,
        'matchDiff': matchDiff,
        'baselineDate': baselineDate?.toIso8601String(),
        'baselineSubMeter': baselineSubMeter,
        'tenantUsage': tenantUsage,
        'tenantSharePercent': tenantSharePercent,
        'tenantBillShare': tenantBillShare,
        'remainingBalance': remainingBalance,
        'warnings': warnings,
      };

  factory Bill.fromJson(Map<String, dynamic> json) {
    double? d(String k) => (json[k] as num?)?.toDouble();
    DateTime? dt(String k) =>
        json[k] == null ? null : DateTime.parse(json[k] as String);
    return Bill(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: dt('updatedAt'),
      gregorianPeriod: json['gregorianPeriod'] as String?,
      ethiopianPeriod: json['ethiopianPeriod'] as String?,
      eeuMeterReading: d('eeuMeterReading') ?? 0,
      eeuConsumption: d('eeuConsumption') ?? 0,
      totalAmount: d('totalAmount') ?? 0,
      matchedDate: dt('matchedDate'),
      matchedMainMeter: d('matchedMainMeter'),
      matchedSubMeter: d('matchedSubMeter'),
      matchDiff: d('matchDiff'),
      baselineDate: dt('baselineDate'),
      baselineSubMeter: d('baselineSubMeter'),
      tenantUsage: d('tenantUsage'),
      tenantSharePercent: d('tenantSharePercent'),
      tenantBillShare: d('tenantBillShare'),
      remainingBalance: d('remainingBalance'),
      warnings: (json['warnings'] as List<dynamic>?)
              ?.map((dynamic e) => e as String)
              .toList() ??
          const <String>[],
    );
  }
}
