import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import 'startup_support.dart';

void main() {
  testWidgets('after the app starts, Turkish plurals are real texts', (
    tester,
  ) async {
    // Fonts and images do not load in the tests
    final hook = FlutterError.onError;
    FlutterError.onError = (_) {};
    late List<Object> escaped;
    late bool started;
    final texts = <String>[];
    await tester.runAsync(() async {
      useTempDocuments();
      escaped = launchApp(tester);
      started = await waitFor(() => splashReleased && uiMounted);
      // Lets what `main()` does not await end
      await Future<void>.delayed(const Duration(milliseconds: 200));
      await LocaleSettings.instance.loadLocale(AppLocale.tr);
      final t = LocaleSettings.instance.getTranslations(AppLocale.tr);
      texts.addAll([
        // Turkish ones
        t.transaction.display(n: 1),
        t.transaction.display(n: 2),
        // Not translated to Turkish, they come from the base language
        t.debts.details.overdue_by(n: 5),
        t.debts.details.in_days(n: 1),
      ]);
    });
    await closeApp(tester);
    FlutterError.onError = hook;

    expect(started, isTrue, reason: '$escaped');
    expect(texts, ['İşlem', 'İşlemler', 'Overdue by 5 days', 'In 1 day']);
  });
}
