import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Displays [page] with the theme, the translations and the navigator of the
/// app, over an empty page to go back to.
Future<void> pumpApp(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    TranslationProvider(
      child: Builder(
        builder: (context) => MaterialApp(
          navigatorKey: navigatorKey,
          scaffoldMessengerKey: snackbarKey,
          theme: getThemeData(
            context,
            isDark: false,
            amoledMode: false,
            lightDynamic: null,
            darkDynamic: null,
            accentColor: 'auto',
          ),
          locale: TranslationProvider.of(context).flutterLocale,
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const Scaffold(body: SizedBox()),
        ),
      ),
    ),
  );

  unawaited(
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => Material(child: page)),
    ),
  );
  await settle(tester);
}

/// The database works in real time, and the animations in the fake one
Future<void> settle(WidgetTester tester, [int times = 12]) async {
  for (var i = 0; i < times; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Same as [settle], but until [isDone]
Future<void> settleUntil(WidgetTester tester, bool Function() isDone) async {
  for (var i = 0; i < 100 && !isDone(); i++) {
    await settle(tester, 1);
  }
  await settle(tester, 2);
}

Future<T> real<T>(WidgetTester tester, Future<T> Function() action) async =>
    (await tester.runAsync(action)) as T;

/// Removes the widgets, for the streams and the snackbars to end their timers
Future<void> closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 10));
}
