import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/calculator/models/rate_source.dart';

import '../../support/app_database.dart';
import 'calculator_support.dart';

void main() {
  useCalculatorEnvironment();
  setUpAll(loadRates);

  void test(String name, Future<void> Function(WidgetTester tester) body) =>
      testWidgets(name, (tester) async {
        await openCalculator(tester);
        await body(tester);
        await closeCalculator(tester);
      });

  test('types decimals with the comma', (tester) async {
    await press(tester, 'C12,50');
    expect(topPane(tester), 'USD=12,50');
    expect(bottomPane(tester), 'VES=6.250,00');

    await press(tester, 'C1234,99+1');
    expect(topPane(tester), 'USD=1.235,99');
    await press(tester, '-,5');
    expect(topPane(tester), 'USD=1.235,49');
  });

  test('a number after the result is a new one', (tester) async {
    await press(tester, 'C100+5=');
    expect(topPane(tester), 'USD=105,00');
    await press(tester, '+1');
    expect(topPane(tester), 'USD=106,00');
    await press(tester, '=2');
    expect(topPane(tester), 'USD=2,00');
  });

  test('converts with every source', (tester) async {
    await press(tester, 'C100');

    for (final (source, amount) in [
      (RateSource.paralelo, '50.000,00'),
      (RateSource.promedio, '40.000,00'),
      (RateSource.bcv, '30.000,00'),
    ]) {
      await selectSource(tester, source);
      expect(bottomPane(tester), 'VES=$amount');
    }

    await typeManualRate(tester, '490,5');
    expect(bottomPane(tester), 'VES=49.050,00');
  });

  test('the euro has its own rate', (tester) async {
    await pickCurrency(tester, 'EUR', top: true);
    await press(tester, 'C100');
    expect(bottomPane(tester), 'VES=58.000,00');

    await pickCurrency(tester, 'USD', top: false);
    expect(bottomPane(tester), 'USD=116,00');
    expect(find.text('€ 1 = \$ 1,16'), findsOneWidget);

    // The typed one is against the bolivar
    await selectSource(tester, RateSource.manual);
    expect(bottomPane(tester), 'USD=—');
  });

  test('does not make up the rate of other currencies', (tester) async {
    await pickCurrency(tester, 'COP', top: true);
    await press(tester, 'C100');
    expect(bottomPane(tester), 'VES=—');

    await pickCurrency(tester, 'USD', top: false);
    expect(bottomPane(tester), 'USD=—');
    expect(find.textContaining('entre COP y USD'), findsOneWidget);
  });

  testWidgets('uses the stored rate of other currencies', (tester) async {
    await tester.runAsync(
      () => addRate(4000, currency: 'COP', source: 'auto_frankfurter'),
    );
    await openCalculator(tester);
    await pickCurrency(tester, 'COP', top: true);
    await press(tester, 'C8000');
    expect(bottomPane(tester), 'VES=1.000,00');
    await pickCurrency(tester, 'USD', top: false);
    expect(bottomPane(tester), 'USD=2,00');
    await closeCalculator(tester);
  });

  test('USDT is always the parallel rate', (tester) async {
    await selectSource(tester, RateSource.bcv);
    await pickCurrency(tester, 'USDT', top: true);
    await press(tester, 'C100');
    expect(find.text('Paralelo (USDT)'), findsWidgets);
    expect(bottomPane(tester), 'VES=50.000,00');

    sourceChip(tester).onTap();
    await tester.pump();
    expect(sourceChip(tester).source, RateSource.manual);

    sourceChip(tester).onTap();
    await tester.pump();
    expect(sourceChip(tester).source, RateSource.paralelo);
    expect(bottomPane(tester), 'VES=50.000,00');
  });

  test('leaving USDT keeps the source', (tester) async {
    await selectSource(tester, RateSource.bcv);
    await pickCurrency(tester, 'USDT', top: true);
    await pickCurrency(tester, 'USD', top: true);
    expect(sourceChip(tester).source, RateSource.bcv);
  });

  test('after swapping, the keypad writes on the top', (tester) async {
    await press(tester, 'C100');
    await tester.tap(find.byIcon(Icons.swap_vert));
    await settle(tester, 2);
    expect(topPane(tester), 'VES=50.000,00');
    expect(bottomPane(tester), 'USD=100,00');
    expect(pane(tester, top: true).isActive, isTrue);

    await press(tester, '1000');
    expect(topPane(tester), 'VES=1.000,00');
    expect(bottomPane(tester), 'USD=2,00');
  });

  test('swapping twice does not lose a small amount', (tester) async {
    await press(tester, 'C100');
    await tester.tap(find.byIcon(Icons.swap_vert));
    await tester.pump();
    await press(tester, '1');
    expect(topPane(tester), 'VES=1,00');

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byIcon(Icons.swap_vert));
      await tester.pump();
    }
    expect(topPane(tester), 'VES=1,00');
  });

  test('shares the image and the text', (tester) async {
    final shared = <Map<Object?, Object?>>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/share'),
      (call) async {
        shared.add(call.arguments as Map);
        return '';
      },
    );

    await press(tester, 'C25');
    await tester.tap(find.byIcon(Icons.share_outlined));
    for (var i = 0; i < 20 && shared.isEmpty; i++) {
      await settle(tester, 1);
    }

    expect(shared.single['text'], contains('USD 25,00 = VES 12.500,00'));
    final path = (shared.single['paths']! as List).single as String;
    expect(File(path).readAsBytesSync().sublist(1, 4), 'PNG'.codeUnits);
  });
}
