import 'package:flutter_test/flutter_test.dart';
import 'package:watt_split/models/bill.dart';
import 'package:watt_split/models/snapshot.dart';
import 'package:watt_split/services/calculator.dart';

List<MeterSnapshot> _snaps() => <MeterSnapshot>[
      MeterSnapshot(
          id: 'a', date: DateTime(2025, 12, 18), mainMeter: 96850, subMeter: 4100),
      MeterSnapshot(
          id: 'b', date: DateTime(2025, 12, 19), mainMeter: 96905, subMeter: 4160),
      MeterSnapshot(
          id: 'c', date: DateTime(2025, 12, 20), mainMeter: 96970, subMeter: 4225),
    ];

Bill _prevBill() => Bill(
      id: 'prev',
      createdAt: DateTime(2025, 11, 26),
      gregorianPeriod: 'NOV-2025',
      eeuMeterReading: 96272,
      eeuConsumption: 600,
      totalAmount: 3500,
      matchedDate: DateTime(2025, 11, 26),
      matchedMainMeter: 96270,
      matchedSubMeter: 4000,
    );

void main() {
  group('findClosestSnapshot', () {
    test('picks the snapshot nearest to the EEU reading', () {
      final MeterSnapshot? m = Calculator.findClosestSnapshot(_snaps(), 96912);
      expect(m?.id, 'b');
    });

    test('returns null when there are no snapshots', () {
      expect(Calculator.findClosestSnapshot(const <MeterSnapshot>[], 1), isNull);
    });
  });

  group('calculate', () {
    test('full happy path: 160 kWh -> 25% -> 958.29 ETB', () {
      final CalcResult r = Calculator.calculate(CalcInput(
        eeuMeterReading: 96912,
        eeuConsumption: 640,
        totalAmount: 3833.15,
        snapshots: _snaps(),
        previousBill: _prevBill(),
      ));
      expect(r.tenantUsage, closeTo(160, 0.001));
      expect(r.tenantSharePercent, closeTo(25, 0.001));
      expect(r.tenantBillShare, closeTo(958.2875, 0.001));
      expect(r.remainingBalance, closeTo(2874.8625, 0.001));
      expect(r.warnings, isEmpty);
    });

    test('manual baseline overrides previous bill', () {
      final CalcResult r = Calculator.calculate(CalcInput(
        eeuMeterReading: 96912,
        eeuConsumption: 640,
        totalAmount: 3833.15,
        snapshots: _snaps(),
        previousBill: _prevBill(),
        manualBaselineSubMeter: 4060,
      ));
      expect(r.tenantUsage, closeTo(100, 0.001));
      expect(r.tenantSharePercent, closeTo(15.625, 0.001));
    });

    test('no baseline -> warning and no share', () {
      final CalcResult r = Calculator.calculate(CalcInput(
        eeuMeterReading: 96912,
        eeuConsumption: 640,
        totalAmount: 3833.15,
        snapshots: _snaps(),
      ));
      expect(r.tenantBillShare, isNull);
      expect(r.warnings, isNotEmpty);
    });

    test('no snapshots -> warning and no match', () {
      final CalcResult r = Calculator.calculate(CalcInput(
        eeuMeterReading: 96912,
        eeuConsumption: 640,
        totalAmount: 3833.15,
        snapshots: const <MeterSnapshot>[],
        previousBill: _prevBill(),
      ));
      expect(r.matched, isNull);
      expect(r.warnings, isNotEmpty);
    });

    test('zero consumption is handled without dividing by zero', () {
      final CalcResult r = Calculator.calculate(CalcInput(
        eeuMeterReading: 96912,
        eeuConsumption: 0,
        totalAmount: 3833.15,
        snapshots: _snaps(),
        previousBill: _prevBill(),
      ));
      expect(r.tenantSharePercent, isNull);
      expect(r.warnings, isNotEmpty);
    });

    test('buildBill serialises results onto the Bill', () {
      final Bill b = Calculator.buildBill(
        CalcInput(
          eeuMeterReading: 96912,
          eeuConsumption: 640,
          totalAmount: 3833.15,
          snapshots: _snaps(),
          previousBill: _prevBill(),
          gregorianPeriod: 'DEC-2025',
          ethiopianPeriod: 'TAHISAS 2018',
        ),
        id: 'x',
      );
      expect(b.tenantBillShare, closeTo(958.2875, 0.001));
      expect(b.matchedDate, DateTime(2025, 12, 19));
      final Bill back = Bill.fromJson(b.toJson());
      expect(back.tenantBillShare, closeTo(958.2875, 0.001));
      expect(back.gregorianPeriod, 'DEC-2025');
    });
  });
}
