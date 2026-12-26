import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// [child] with the theme and the texts of the app.
Widget testApp(Widget child) => TranslationProvider(
  child: Builder(
    builder: (context) => MaterialApp(
      theme: getThemeData(
        context,
        isDark: false,
        amoledMode: false,
        lightDynamic: null,
        darkDynamic: null,
        accentColor: '4385be',
      ),
      home: child,
    ),
  ),
);

/// Alternates real time, which the database needs, and frames.
Future<void> settleDatabase(WidgetTester tester, {int rounds = 25}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Removes the widgets and fires the timers that they leave.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 10));
}
