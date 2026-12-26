import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/stats/stats_page.dart';
import 'package:nitido/app/stats/widgets/balance_bar_chart.dart';
import 'package:nitido/app/stats/widgets/movements_distribution/category_stats_modal.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';

import '../../support/app_database.dart';
import '../../support/fonts.dart';
import '../../support/widgets.dart';

const _name = 'Vivienda y servicios básicos del hogar';

/// The real font of the app: with the one of the tests every letter is a square.
Future<void> _loadFonts() async {
  final loader = FontLoader('Nunito');
  for (final file in Directory('assets/fonts/Nunito').listSync()) {
    if (!file.path.endsWith('.ttf')) continue;
    loader.addFont(File(file.path).readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}

Future<void> _spend(String id, double value, String category) => db
    .into(db.transactions)
    .insert(
      TransactionInDB(
        id: id,
        date: DateTime.now(),
        accountID: 'a',
        categoryID: category,
        value: -value,
        type: TransactionType.expense,
        status: TransactionStatus.reconciled,
        isHidden: false,
        createdAt: DateTime.now(),
      ),
    );

Future<void> _category(String id, String name, {String? parent}) => db
    .into(db.categories)
    .insertOnConflictUpdate(
      CategoryInDB(
        id: id,
        name: name,
        iconId: 'home',
        color: parent == null ? '8B7EC8' : null,
        type: parent == null ? CategoryType.E : null,
        displayOrder: 0,
        parentCategoryID: parent,
      ),
    );

/// A bolivar user with big amounts in one category and its [subcategories].
Future<void> _seed(WidgetTester tester, {required int subcategories}) async {
  await tester.runAsync(() async {
    await _loadFonts();
    await setCurrencyMode('single_bs', 'VES', 'USD');
    await addAccount('a', currency: 'VES', iniValue: 1000000);
    await _category('home', _name);
    for (var i = 0; i < subcategories; i++) {
      await _category('sub$i', 'Subcategoría $i', parent: 'home');
      await _spend('t$i', 29000000, 'sub$i');
    }
  });
  Intl.defaultLocale = 'es';
}

Future<void> _openSheet(WidgetTester tester, {double textScale = 1}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 800);
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    wrapWithApp(const StatsPage(initialIndex: 2), textScale: textScale),
  );
  await settle(tester, 40);
  await tester.ensureVisible(find.text(_name));
  await settle(tester, 5);
  await tester.tap(find.text(_name));
  await settle(tester, 20);
}

/// The words of the texts inside [finder] that are split in two lines.
List<String> _splitWords(WidgetTester tester, Finder finder) {
  final split = <String>[];
  final texts = find.descendant(of: finder, matching: find.byType(RichText));

  for (final element in texts.evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    final text = paragraph.text.toPlainText();
    for (final word in RegExp(r'[A-Za-zÀ-ú]+').allMatches(text)) {
      final lines = paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: word.start, extentOffset: word.end),
          )
          .map((box) => box.top.round())
          .toSet();
      if (lines.length > 1) split.add(word.group(0)!);
    }
  }

  return split;
}

void main() {
  useAppDatabaseInWidgets();
  setUpAll(skipFontsDownload);

  testWidgets('a big amount does not split the names of the categories', (
    tester,
  ) async {
    await _seed(tester, subcategories: 2);
    await _openSheet(tester, textScale: 1.3);

    expect(_splitWords(tester, find.byType(StatsPage)), isEmpty);
    expect(_splitWords(tester, find.byType(CategoryStatsModal)), isEmpty);
    await unmount(tester);
  });

  testWidgets('big text does not split the amounts of the chart axis', (
    tester,
  ) async {
    await _seed(tester, subcategories: 0);
    await tester.runAsync(() => _spend('t', 610000000, 'home'));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrapWithApp(
        const BalanceBarChart(
          dateRange: DatePeriodState(datePeriod: DatePeriod.allTime()),
        ),
        textScale: 1.3,
      ),
    );
    await settle(tester, 20);

    final labels = find.descendant(
      of: find.byType(BarChart),
      matching: find.byType(RichText),
    );
    expect(textOf(tester, find.byType(BarChart)), contains('600M'));
    for (final element in labels.evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      final text = paragraph.text.toPlainText();
      final lines = paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: text.length),
          )
          .map((box) => box.top.round())
          .toSet();
      expect(lines, hasLength(1), reason: text);
    }
    await unmount(tester);
  });

  testWidgets('a long category sheet still closes dragging it down', (
    tester,
  ) async {
    await _seed(tester, subcategories: 15);
    await _openSheet(tester);

    // The list scrolls inside the sheet
    final last = find.text('Subcategoría 14');
    await tester.scrollUntilVisible(
      last,
      300,
      scrollable: find
          .descendant(
            of: find.byType(CategoryStatsModal),
            matching: find.byType(Scrollable),
          )
          .last,
    );
    expect(last.hitTestable(), findsOneWidget);

    // And the header above it still drags the sheet
    await tester.fling(
      find.descendant(
        of: find.byType(CategoryStatsModal),
        matching: find.text(_name),
      ),
      const Offset(0, 600),
      2000,
    );
    await settle(tester, 30);

    expect(find.byType(CategoryStatsModal), findsNothing);
    await unmount(tester);
  });
}
