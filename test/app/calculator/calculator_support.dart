import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/calculator/calculator.page.dart';
import 'package:nitido/app/calculator/models/rate_source.dart';
import 'package:nitido/app/calculator/widgets/calculator_keypad.dart';
import 'package:nitido/app/calculator/widgets/currency_amount_pane.dart';
import 'package:nitido/app/calculator/widgets/rate_source_chip.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/services/dolar_api_service.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../support/app_database.dart';

/// Real database, in Spanish and with the dollar as the preferred currency.
void useCalculatorEnvironment() {
  useAppDatabase();

  setUpAll(() async {
    await initializeDateFormatting();
    await LocaleSettings.setLocaleRaw('es');
    Intl.defaultLocale = 'es';
  });
}

String _rates(double oficial, double paralelo) =>
    '['
    '{"fuente":"oficial","nombre":"Oficial","compra":null,"venta":null,'
    '"promedio":$oficial,"fechaActualizacion":"2026-04-27T08:00:00Z"},'
    '{"fuente":"paralelo","nombre":"Paralelo","compra":null,"venta":null,'
    '"promedio":$paralelo,"fechaActualizacion":"2026-04-27T08:00:00Z"}]';

/// USD: BCV 300, parallel 500. EUR: BCV 350, parallel 580.
Future<http.Response> ratesResponse(http.Request request) async =>
    http.Response(
      request.url.path.endsWith('/euros') ? _rates(350, 580) : _rates(300, 500),
      200,
    );

MockClient offlineClient() =>
    MockClient((_) async => throw http.ClientException('offline'));

Future<void> loadRates() => http.runWithClient(
  () => DolarApiService.instance.fetchAll(),
  () => MockClient(ratesResponse),
);

/// Lets the database (real time) and the animations (fake time) advance.
Future<void> settle(WidgetTester tester, [int rounds = 8]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openCalculator(WidgetTester tester) async {
  // 800 dp wide: the font of the tests is wider than the real one
  tester.view.physicalSize = const Size(2400, 2700);
  tester.view.devicePixelRatio = 3;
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
          home: const CalculatorPage(),
        ),
      ),
    ),
  );
  await settle(tester, 12);
}

/// Unmounts the page, to not leave timers of drift.
Future<void> closeCalculator(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await settle(tester, 3);
}

const _keys = {
  '0': KeypadKey.digit0,
  '1': KeypadKey.digit1,
  '2': KeypadKey.digit2,
  '3': KeypadKey.digit3,
  '4': KeypadKey.digit4,
  '5': KeypadKey.digit5,
  '6': KeypadKey.digit6,
  '7': KeypadKey.digit7,
  '8': KeypadKey.digit8,
  '9': KeypadKey.digit9,
  ',': KeypadKey.decimal,
  '+': KeypadKey.plus,
  '-': KeypadKey.minus,
  'C': KeypadKey.clear,
  '=': KeypadKey.equals,
};

Future<void> press(WidgetTester tester, String keys) async {
  for (final key in keys.split('')) {
    tester
        .widget<CalculatorKeypad>(find.byType(CalculatorKeypad))
        .onKey(_keys[key]!);
    await tester.pump();
  }
}

CurrencyAmountPane pane(WidgetTester tester, {required bool top}) =>
    tester.widget(find.byType(CurrencyAmountPane).at(top ? 0 : 1));

/// Like `USD=100,00`.
String topPane(WidgetTester tester) {
  final p = pane(tester, top: true);
  return '${p.currency.code}=${p.displayValue}';
}

String bottomPane(WidgetTester tester) {
  final p = pane(tester, top: false);
  return '${p.currency.code}=${p.displayValue}';
}

Future<void> pickCurrency(
  WidgetTester tester,
  String code, {
  required bool top,
}) async {
  final p = pane(tester, top: top);
  p.onCurrencyChanged(p.availableCurrencies.firstWhere((c) => c.code == code));
  await tester.pump();
}

RateSourceChip sourceChip(WidgetTester tester) =>
    tester.widget(find.byType(RateSourceChip));

Future<void> selectSource(WidgetTester tester, RateSource source) async {
  for (var i = 0; i < 4 && sourceChip(tester).source != source; i++) {
    sourceChip(tester).onTap();
    await tester.pump();
  }
}

Future<void> typeManualRate(WidgetTester tester, String rate) async {
  await selectSource(tester, RateSource.manual);
  await tester.tap(find.byType(TextFormField));
  await settle(tester, 2);
  await press(tester, rate);
}
