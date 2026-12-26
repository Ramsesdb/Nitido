import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Shows a [page] with the theme and the navigator of the app, in a screen big
/// enough for not having to scroll.
Future<void> pumpPage(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(1200, 6000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.es));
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
          home: page,
        ),
      ),
    ),
  );
  await settle(tester);
}

/// Lets the database work, that does not use the fake clock of the tests.
Future<void> settle(WidgetTester tester, [int rounds = 20]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Waits until [finder] appears.
Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 200 && finder.evaluate().isEmpty; i++) {
    await settle(tester, 1);
  }
  expect(finder, findsWidgets);
  await settle(tester, 5);
}

/// Removes the page, so there are no timers left at the end of the test.
Future<void> closePage(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await settle(tester, 5);
  await tester.pump(const Duration(seconds: 10));
}
