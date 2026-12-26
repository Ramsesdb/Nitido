import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The database works in real time, and the animations in the fake one
Future<void> settle(WidgetTester tester, [int times = 12]) async {
  for (var i = 0; i < times; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Runs [action], which uses the database, out of the fake time of the test.
Future<T> real<T>(WidgetTester tester, Future<T> Function() action) async =>
    (await tester.runAsync(action)) as T;

/// Shows an empty page of the app, in English, and returns its context. The font
/// of the tests is wider than the real one, so some pages need a [textScale].
Future<BuildContext> pumpApp(
  WidgetTester tester, {
  double textScale = 1,
}) async {
  await LocaleSettings.setLocale(AppLocale.en);
  appStateSettings[SettingKey.font] = '0';
  appStateSettings[SettingKey.accentColor] = 'auto';
  appStateSettings[SettingKey.amoledMode] = '0';
  appStateSettings[SettingKey.themeMode] = 'system';

  await tester.binding.setSurfaceSize(const Size(1400, 1800));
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
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: child!,
          ),
          home: const Scaffold(key: ValueKey('home'), body: SizedBox()),
        ),
      ),
    ),
  );

  return tester.element(find.byKey(const ValueKey('home')));
}

Future<void> openPage(WidgetTester tester, Widget page) async {
  await pumpApp(tester);
  unawaited(
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => page),
    ),
  );
  await settle(tester);
}

/// Lets the timers of the page finish, and removes it.
Future<void> closeApp(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await settle(tester, 5);
  await tester.pumpWidget(const SizedBox());
  await settle(tester, 5);
}
