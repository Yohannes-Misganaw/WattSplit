import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watt_split/state/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('snapshots persist and reload', () async {
    final AppState a = AppState();
    await a.load();
    await a.addSnapshot(
        date: DateTime(2025, 12, 19), mainMeter: 96905, subMeter: 4160);
    expect(a.snapshots.length, 1);

    final AppState b = AppState();
    await b.load();
    expect(b.snapshots.length, 1);
    expect(b.snapshots.first.mainMeter, 96905);
  });

  test('snapshots are returned newest-first', () async {
    final AppState a = AppState();
    await a.load();
    await a.addSnapshot(
        date: DateTime(2025, 12, 18), mainMeter: 1, subMeter: 1);
    await a.addSnapshot(
        date: DateTime(2025, 12, 20), mainMeter: 2, subMeter: 2);
    expect(a.snapshots.first.date, DateTime(2025, 12, 20));
  });

  test('previewBill computes share using the latest finalized bill', () async {
    final AppState a = AppState();
    await a.load();
    await a.addSnapshot(
        date: DateTime(2025, 11, 26), mainMeter: 96270, subMeter: 4000);
    await a.addSnapshot(
        date: DateTime(2025, 12, 19), mainMeter: 96905, subMeter: 4160);

    final nov = a.previewBill(
      eeuMeterReading: 96270,
      eeuConsumption: 600,
      totalAmount: 3500,
      gregorianPeriod: 'NOV-2025',
      manualBaselineSubMeter: 3900,
    );
    await a.addBill(nov);

    final dec = a.previewBill(
      eeuMeterReading: 96912,
      eeuConsumption: 640,
      totalAmount: 3833.15,
      gregorianPeriod: 'DEC-2025',
    );
    expect(dec.baselineSubMeter, 4000);
    expect(dec.tenantUsage, closeTo(160, 0.001));
    expect(dec.tenantSharePercent, closeTo(25, 0.001));
  });

  test('deleteBill removes from history', () async {
    final AppState a = AppState();
    await a.load();
    final b = a.previewBill(
      eeuMeterReading: 100,
      eeuConsumption: 10,
      totalAmount: 100,
      manualBaselineSubMeter: 0,
    );
    await a.addBill(b);
    expect(a.bills.length, 1);
    await a.deleteBill(b.id);
    expect(a.bills, isEmpty);
  });
}
