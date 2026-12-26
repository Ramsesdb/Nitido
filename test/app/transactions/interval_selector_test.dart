import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/form/widgets/custom_interval_selector.dart';
import 'package:nitido/core/models/transaction/recurrency_data.dart';
import 'package:nitido/core/routes/route_utils.dart';

import '../../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  testWidgets('a rule repeats every 1 or more periods', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    RecurrencyData? rule;
    await tester.pumpWidget(
      wrapWithApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                rule = await RouteUtils.pushRoute<RecurrencyData>(
                  const IntervalSelectorPage(),
                ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);

    final each = find.byType(TextFormField).first;
    await tester.enterText(each, '0');
    await tester.tap(find.text('Continuar'));
    await settle(tester);

    expect(find.text('Debe ser mayor que 0'), findsOneWidget);
    expect(find.byType(IntervalSelectorPage), findsOneWidget);
    expect(rule, isNull);

    await tester.enterText(each, '2');
    await tester.tap(find.text('Continuar'));
    await settle(tester);

    expect(find.byType(IntervalSelectorPage), findsNothing);
    expect(rule?.intervalEach, 2);
  });
}
