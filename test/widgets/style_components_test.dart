import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/choice_pills.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';
import 'package:nitido/core/presentation/widgets/trending_value.dart';

import '../support/widgets.dart';

double _contrast(Color a, Color b) {
  final lighter = max(a.computeLuminance(), b.computeLuminance());
  final darker = min(a.computeLuminance(), b.computeLuminance());

  return (lighter + 0.05) / (darker + 0.05);
}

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
    expect(icons[0].color, colors.dangerText);
    expect(icons[1].color, colors.successText);
    expect(icons[2].color, colors.successText);
    expect(textOf(tester), isNot(contains('NaN')));
  });

  testWidgets('the texts of the pill of a change can be read', (tester) async {
    await tester.pumpWidget(
      wrapWithApp(
        const Column(
          children: [
            TrendingValue(percentage: 0.2, afterText: 'vs ant.'),
            TrendingValue(percentage: -0.2, afterText: 'vs ant.'),
          ],
        ),
      ),
    );
    await settle(tester, 2);
    final column = tester.element(find.byType(Column));
    final background = Theme.of(column).scaffoldBackgroundColor;
    final texts = tester.widgetList<Text>(find.text(' vs ant.')).toList();
    final pills = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(TrendingValue),
            matching: find.byType(DecoratedBox),
          ),
        )
        .toList();

    expect(pills, hasLength(2));
    for (final (index, pill) in pills.indexed) {
      final tint = (pill.decoration as BoxDecoration).color!;
      // What is advised for small texts
      expect(
        _contrast(
          texts[index].style!.color!,
          Color.alphaBlend(tint, background),
        ),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  testWidgets('the options fit in a narrow screen with big texts', (
    tester,
  ) async {
    String? chosen;
    await showNarrow(
      tester,
      ChoicePills<String>(
        selected: '1M',
        onSelected: (value) => chosen = value,
        options: const [
          ChoicePill('1W', '1S'),
          ChoicePill('1M', '1M'),
          ChoicePill('6M', '6M'),
          ChoicePill('1Y', '1A'),
          ChoicePill('max', 'MAX'),
          ChoicePill('custom', 'Calendario', icon: Icons.calendar_month),
        ],
      ),
    );

    await tester.tap(find.byIcon(Icons.calendar_month));

    expect(chosen, 'custom');
    expect(
      tester.getRect(find.byType(ChoicePills<String>)).right,
      lessThan(360),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('an empty state without illustration fits in a card', (
    tester,
  ) async {
    await showNarrow(
      tester,
      const NoResults(
        showIllustration: false,
        icon: Icons.account_balance_wallet,
        description: 'Aun no hay cuentas creadas',
      ),
    );

    expect(find.byIcon(Icons.account_balance_wallet), findsOneWidget);
    expect(tester.getSize(find.byType(NoResults)).height, lessThan(160));
  });

  testWidgets('a big title goes into the bar when the page is scrolled', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithApp(
        PageFramework(
          title: 'Cuentas',
          largeTitle: true,
          body: ListView(
            children: [
              for (var i = 0; i < 40; i++) ListTile(title: Text('fila $i')),
            ],
          ),
        ),
      ),
    );
    await settle(tester, 2);
    final title = find.text('Cuentas').last;
    final expanded = tester.getTopLeft(title).dy;

    await tester.drag(find.text('fila 5'), const Offset(0, -400));
    await settle(tester, 2);

    expect(
      tester.getTopLeft(find.text('Cuentas').first).dy,
      lessThan(expanded),
    );
    expect(find.text('Cuentas'), findsWidgets);
    expect(find.text('fila 0'), findsNothing);
  });
}
