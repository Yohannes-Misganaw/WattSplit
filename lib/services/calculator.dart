import '../models/bill.dart';
import '../models/snapshot.dart';

class CalcInput {
  const CalcInput({
    required this.eeuMeterReading,
    required this.eeuConsumption,
    required this.totalAmount,
    required this.snapshots,
    this.previousBill,
    this.manualBaselineSubMeter,
    this.gregorianPeriod,
    this.ethiopianPeriod,
  });

  final double eeuMeterReading;
  final double eeuConsumption;
  final double totalAmount;

  final List<MeterSnapshot> snapshots;

  final Bill? previousBill;

  final double? manualBaselineSubMeter;

  final String? gregorianPeriod;
  final String? ethiopianPeriod;
}

class CalcResult {
  const CalcResult({
    this.matched,
    this.matchDiff,
    this.baselineDate,
    this.baselineSubMeter,
    this.tenantUsage,
    this.tenantSharePercent,
    this.tenantBillShare,
    this.remainingBalance,
    this.warnings = const <String>[],
  });

  final MeterSnapshot? matched;
  final double? matchDiff;
  final DateTime? baselineDate;
  final double? baselineSubMeter;
  final double? tenantUsage;
  final double? tenantSharePercent;
  final double? tenantBillShare;
  final double? remainingBalance;
  final List<String> warnings;

  bool get isComplete => tenantBillShare != null;
}

class Calculator {
  Calculator._();

  static MeterSnapshot? findClosestSnapshot(
    List<MeterSnapshot> snapshots,
    double eeuMeterReading,
  ) {
    if (snapshots.isEmpty) return null;
    MeterSnapshot best = snapshots.first;
    double bestDiff = (best.mainMeter - eeuMeterReading).abs();
    for (final MeterSnapshot s in snapshots.skip(1)) {
      final double diff = (s.mainMeter - eeuMeterReading).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        best = s;
      }
    }
    return best;
  }

  static CalcResult calculate(CalcInput input) {
    final List<String> warnings = <String>[];

    final MeterSnapshot? matched =
        findClosestSnapshot(input.snapshots, input.eeuMeterReading);

    if (matched == null) {
      warnings.add(
        'No snapshots logged for this cycle — log daily readings during the '
        '24th–30th window so a reader-visit day can be matched.',
      );
      return CalcResult(warnings: warnings);
    }

    final double matchDiff =
        (matched.mainMeter - input.eeuMeterReading).abs();
    if (matchDiff > 50) {
      warnings.add(
        'Closest snapshot is ${matchDiff.toStringAsFixed(0)} kWh away from the '
        'EEU reading. The reader-visit day may not be logged — consider '
        'adding the missing snapshot.',
      );
    }

    double? baselineSubMeter = input.manualBaselineSubMeter;
    DateTime? baselineDate;
    if (baselineSubMeter == null && input.previousBill != null) {
      baselineSubMeter = input.previousBill!.matchedSubMeter;
      baselineDate = input.previousBill!.matchedDate;
    }

    if (baselineSubMeter == null) {
      warnings.add(
        'No previous baseline reading found. Enter last cycle\'s tenant '
        'sub-meter reading to compute this cycle\'s usage.',
      );
      return CalcResult(
        matched: matched,
        matchDiff: matchDiff,
        warnings: warnings,
      );
    }

    final double tenantUsage = matched.subMeter - baselineSubMeter;
    if (tenantUsage < 0) {
      warnings.add(
        'Tenant usage is negative (${tenantUsage.toStringAsFixed(1)} kWh). '
        'Check that the baseline and current sub-meter readings are not '
        'swapped, or that the meter did not roll over.',
      );
    }

    double? sharePercent;
    double? billShare;
    double? remaining;
    if (input.eeuConsumption > 0) {
      sharePercent = (tenantUsage / input.eeuConsumption) * 100;
      billShare = input.totalAmount * (sharePercent / 100);
      remaining = input.totalAmount - billShare;
      if (sharePercent > 100) {
        warnings.add(
          'Tenant share exceeds 100% of the compound total — verify the '
          'sub-meter readings and the matched day.',
        );
      }
    } else {
      warnings.add('EEU total consumption is zero — cannot compute a share.');
    }

    return CalcResult(
      matched: matched,
      matchDiff: matchDiff,
      baselineDate: baselineDate,
      baselineSubMeter: baselineSubMeter,
      tenantUsage: tenantUsage,
      tenantSharePercent: sharePercent,
      tenantBillShare: billShare,
      remainingBalance: remaining,
      warnings: warnings,
    );
  }

  static Bill buildBill(CalcInput input, {required String id}) {
    final CalcResult r = calculate(input);
    return Bill(
      id: id,
      createdAt: DateTime.now(),
      gregorianPeriod: input.gregorianPeriod,
      ethiopianPeriod: input.ethiopianPeriod,
      eeuMeterReading: input.eeuMeterReading,
      eeuConsumption: input.eeuConsumption,
      totalAmount: input.totalAmount,
      matchedDate: r.matched?.date,
      matchedMainMeter: r.matched?.mainMeter,
      matchedSubMeter: r.matched?.subMeter,
      matchDiff: r.matchDiff,
      baselineDate: r.baselineDate,
      baselineSubMeter: r.baselineSubMeter,
      tenantUsage: r.tenantUsage,
      tenantSharePercent: r.tenantSharePercent,
      tenantBillShare: r.tenantBillShare,
      remainingBalance: r.remainingBalance,
      warnings: r.warnings,
    );
  }
}
