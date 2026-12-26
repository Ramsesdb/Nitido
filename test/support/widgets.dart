import 'dart:collection';

import 'package:drift/drift.dart' show TableUpdate;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import 'app_database.dart';

/// Same as [useAppDatabase], to show the real widgets of the app with it.
void useAppDatabaseInWidgets() {
  useAppDatabase();

  setUpAll(() async {
    await HiddenModeService.instance.init();
    // Outside of the fake clock of the first test, or the next ones would never
    // get the events
    HiddenModeService.instance.visibleAccountIdsStream.listen((_) {});
  });

  setUp(() async {
    await LocaleSettings.setLocale(AppLocale.es);
    await setCurrencyMode('dual', 'USD', 'VES');
  });
}

Future<void> setCurrencyMode(
  String mode,
  String preferred, [
  String? secondary,
]) async {
  final settings = UserSettingService.instance;

  await settings.setItem(SettingKey.currencyMode, mode);
  await settings.setItem(SettingKey.preferredCurrency, preferred);
  await settings.setItem(SettingKey.secondaryCurrency, secondary);
}

Widget wrapWithApp(Widget child, {double textScale = 1}) => TranslationProvider(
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
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(body: child),
    ),
  ),
);

/// Lets the database answer, and builds the widgets with it.
Future<void> settle(WidgetTester tester, [int times = 12]) async {
  for (var i = 0; i < times; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await settle(tester, 4);
}

/// All the visible texts, joined in the order of the widgets.
String textOf(WidgetTester tester, [Finder? within]) => tester
    .widgetList<RichText>(
      within == null
          ? find.byType(RichText)
          : find.descendant(of: within, matching: find.byType(RichText)),
    )
    .map((widget) => widget.text.toPlainText())
    .where((text) => text.trim().isNotEmpty)
    .join('|');

/// Number of queries that somebody is watching. Each one is repeated every time
/// that its tables change.
int countLiveQueries() {
  final probe = _Probe();
  // ignore: invalid_use_of_internal_member
  db.streamQueries.handleTableUpdates(probe);
  return probe.asked;
}

class _Probe extends SetBase<TableUpdate> {
  int asked = 0;

  @override
  Iterable<TableUpdate> where(bool Function(TableUpdate) test) {
    asked++;
    return const [];
  }

  @override
  bool add(TableUpdate value) => false;
  @override
  bool contains(Object? element) => false;
  @override
  Iterator<TableUpdate> get iterator => const <TableUpdate>[].iterator;
  @override
  int get length => 0;
  @override
  TableUpdate? lookup(Object? element) => null;
  @override
  bool remove(Object? value) => false;
  @override
  Set<TableUpdate> toSet() => this;
}
