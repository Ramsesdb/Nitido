import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// To be called in a `setUp`, before using [appWith]
Future<void> setUpAppWidgets() async {
  await LocaleSettings.setLocale(AppLocale.en);
  appStateSettings[SettingKey.font] = '0';
  appStateSettings[SettingKey.accentColor] = 'auto';
  appStateSettings[SettingKey.amoledMode] = '0';
  appStateSettings[SettingKey.themeMode] = 'system';
}

/// [child] with everything that the screens need from the app around them
Widget appWith(Widget child) => TranslationProvider(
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
      home: Scaffold(body: child),
    ),
  ),
);

Future<void> openApp(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(appWith(child));
}

Future<Account> readAccount(String id) async =>
    (await AccountService.instance.getAccountById(id).first)!;

/// The database, the files and the isolates work in real time, and the
/// animations in the fake one. Waits for both until [done].
Future<void> settle(
  WidgetTester tester, {
  bool Function()? done,
  int times = 400,
}) async {
  for (var i = 0; i < times; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    if (done != null && done()) return;
  }
}

/// Leaves no timers of the screens or of their database queries behind
Future<void> closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 90));
}
