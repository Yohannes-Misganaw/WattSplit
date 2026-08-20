import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watt_split/main.dart';
import 'package:watt_split/state/app_state.dart';

void main() {
  testWidgets('boots to the dashboard (English) with an empty state',
      (tester) async {
    SharedPreferences.setMockInitialValues(
      <String, Object>{'watt_split.locale.v1': 'en'},
    );
    final AppState state = AppState();
    await state.load();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const WattSplitApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WattSplit'), findsOneWidget);
    expect(find.text('No bill calculated yet'), findsOneWidget);
    expect(find.text('Snapshots'), findsWidgets);
    expect(find.text('Bills'), findsWidgets);
  });

  testWidgets('defaults to Amharic and shows Amharic strings', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final AppState state = AppState();
    await state.load();
    expect(state.isAmharic, isTrue);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const WattSplitApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('እስካሁን የተሰላ ሂሳብ የለም'), findsOneWidget);
    expect(find.text('ዳሽቦርድ'), findsWidgets);
  });
}
