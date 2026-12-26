import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nitido/app/calculator/models/rate_source.dart';

import '../../support/app_database.dart';
import 'calculator_support.dart';

/// The app has just been opened, so nothing has been downloaded yet. The last
/// test downloads the rates, and they stay in memory for the following ones.
void main() {
  useCalculatorEnvironment();

  Future<void> run(
    WidgetTester tester,
    MockClient client,
    Future<void> Function() body, {
    Future<void> Function()? stored,
  }) async {
    if (stored != null) await tester.runAsync(stored);

    await http.runWithClient(() async {
      await openCalculator(tester);
      await body();
      await closeCalculator(tester);
    }, () => client);
  }

  final yesterday = DateTime.now().subtract(const Duration(days: 1));

  testWidgets('without any rate, the user can type it', (tester) async {
    await run(tester, offlineClient(), () async {
      expect(sourceChip(tester).source, RateSource.manual);
      expect(find.textContaining('Sin tasa en caché'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await settle(tester, 2);
      expect(find.textContaining('No se pudieron actualizar'), findsOneWidget);
    });
  });

  testWidgets('uses the stored rates, with their date', (tester) async {
    await run(
      tester,
      offlineClient(),
      stored: () async {
        await addRate(300, date: yesterday);
        await addRate(500, date: yesterday, source: 'paralelo');
        // Typed by the user: it is not the one of any market
        await addRate(900, source: 'manual');
      },
      () async {
        await press(tester, 'C100');
        expect(sourceChip(tester).source, RateSource.paralelo);
        expect(bottomPane(tester), 'VES=50.000,00');
        expect(
          sourceChip(tester).lastFetched!.difference(yesterday).inSeconds,
          0,
        );

        await selectSource(tester, RateSource.bcv);
        expect(bottomPane(tester), 'VES=30.000,00');
      },
    );
  });

  testWidgets('does not show the official rate as the parallel one', (
    tester,
  ) async {
    await run(tester, offlineClient(), stored: () => addRate(300), () async {
      await press(tester, 'C100');
      expect(sourceChip(tester).source, RateSource.bcv);
      expect(bottomPane(tester), 'VES=30.000,00');

      await selectSource(tester, RateSource.paralelo);
      expect(bottomPane(tester), 'VES=—');
    });
  });

  testWidgets('goes to the parallel rate when it is downloaded', (
    tester,
  ) async {
    var isOnline = false;
    final client = MockClient((request) async {
      if (!isOnline) throw http.ClientException('offline');
      return ratesResponse(request);
    });

    await run(tester, client, () async {
      expect(sourceChip(tester).source, RateSource.manual);

      isOnline = true;
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await settle(tester, 4);
      await press(tester, 'C100');
      expect(sourceChip(tester).source, RateSource.paralelo);
      expect(bottomPane(tester), 'VES=50.000,00');
    });
  });
}
