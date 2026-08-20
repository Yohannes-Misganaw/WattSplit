import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/home_shell.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'utils/formatters.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppState appState = AppState();
  await appState.load();
  unawaited(appState.syncNow(silent: true));
  runApp(
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const WattSplitApp(),
    ),
  );
}

class WattSplitApp extends StatelessWidget {
  const WattSplitApp({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();

    Fmt.amharic = state.isAmharic;
    Fmt.geez = state.useGeezNumerals;

    return MaterialApp(
      title: 'WattSplit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: state.locale,
      supportedLocales: AppState.supportedLocales,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomeShell(),
    );
  }
}
