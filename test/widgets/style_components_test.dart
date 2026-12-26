import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/trending_value.dart';

import '../support/app_database.dart';
import '../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  /// Shows [child] in a narrow phone with big texts, where things do not fit.
  Future<void> showNarrow(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrapWithApp(
        SingleChildScrollView(
          child: Padding(padding: const EdgeInsets.all(12), child: child),
        ),
        textScale: 1.3,
      ),
    );
    await settle(tester, 2);
  }

  testWidgets('a long title does not push away the action of its card', (
    tester,
  ) async {
    var taps = 0;
    await showNarrow(
      tester,
      CardWithHeader(
        title: 'Cuentas de ahorro para el viaje a la playa con la familia',
        headerAction: CardHeaderAction(
          text: 'Crear cuenta',
          icon: Icons.add,
          onTap: () => taps++,
        ),
        body: const Text('body'),
      ),
    );

    await tester.tap(find.text('Crear cuenta'));

    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a change is painted by what it means', (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        const Column(
          children: [
            TrendingValue(percentage: 0.2, inverse: true),
            TrendingValue(percentage: -0.2, inverse: true),
            TrendingValue(percentage: 0.2),
            // Under one per cent it can not be told without decimals
            TrendingValue(percentage: 0.004, showPercentageDecimals: false),
            TrendingValue(percentage: double.nan),
            TrendingValue(),
          ],
        ),
      ),
    );
    await settle(tester, 2);

    final colors = AppColors.of(tester.element(find.byType(Column)));
    final icons = tester.widgetList<Icon>(find.byType(Icon)).toList();

    expect(icons.map((icon) => icon.semanticLabel), [
      'Subió',
      'Bajó',
      'Subió',
      'Sin cambios',
    ]);
    expect(icons[0].color, colors.danger);
    expect(icons[1].color, colors.success);
    expect(icons[2].color, colors.success);
    expect(textOf(tester), isNot(contains('NaN')));
  });
}
