import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/categories/selectors/category_picker.dart';
import 'package:nitido/app/chat/models/chat_card_payload.dart';
import 'package:nitido/app/chat/widgets/cards/account_pick_card.dart';
import 'package:nitido/app/chat/widgets/cards/balance_card.dart';
import 'package:nitido/app/chat/widgets/cards/expense_card.dart';
import 'package:nitido/app/chat/widgets/chat_empty_state.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';

import '../support/app_database.dart';
import '../support/widgets.dart';

const _bolivar = CurrencyInDB(
  code: 'VES',
  symbol: 'Bs.',
  name: 'Bolivar',
  decimalPlaces: 2,
  isDefault: false,
  type: 0,
);

const _longName = 'Electrodomésticos y reparaciones del hogar';

void main() {
  useAppDatabaseInWidgets();

  setUp(() => PrivateModeService.instance.setPrivateMode(false));

  /// Shows [child] in a narrow phone.
  Future<void> showNarrow(
    WidgetTester tester,
    Widget child, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrapWithApp(
        SingleChildScrollView(
          child: Padding(padding: const EdgeInsets.all(12), child: child),
        ),
        textScale: textScale,
      ),
    );
    await settle(tester, 6);
  }

  Future<void> hideAmounts(WidgetTester tester) async {
    await tester.runAsync(
      () => PrivateModeService.instance.setPrivateMode(true),
    );
    await settle(tester, 2);
  }

  bool isCut(WidgetTester tester, Finder text) =>
      tester.renderObject<RenderParagraph>(text).didExceedMaxLines;

  bool isBlurred(WidgetTester tester, Finder finder) => tester
      .widgetList<ImageFiltered>(
        find.ancestor(of: finder, matching: find.byType(ImageFiltered)),
      )
      .any((filter) => filter.enabled);

  const cards = Column(
    children: [
      BalanceCard(
        BalancePayload(
          kickerLabel: 'Saldo total',
          total: 123456789.12,
          currency: _bolivar,
          breakdown: [
            BalanceBreakdownRow(
              currency: _bolivar,
              amount: 98765432.1,
              percent: 1,
            ),
          ],
        ),
      ),
      ExpenseCard(
        ExpensePayload(
          kickerLabel: 'Gastos de este mes',
          total: 12345678.9,
          currency: _bolivar,
          categories: [
            ExpenseCategoryRow(
              label: _longName,
              dotColor: Colors.orange,
              amount: 9876543.21,
              percent: 1,
            ),
          ],
        ),
      ),
    ],
  );

  testWidgets('the cards of the chat never cut an amount', (tester) async {
    await showNarrow(tester, cards, textScale: 2);

    final amounts = find.descendant(
      of: find.byType(CurrencyDisplayer),
      matching: find.byType(RichText),
    );
    expect(amounts, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      expect(isCut(tester, amounts.at(i)), isFalse);
    }

    await unmount(tester);
  });

  testWidgets('a shrunk amount is as blurred as the rest in private mode', (
    tester,
  ) async {
    await showNarrow(tester, cards, textScale: 2);
    await hideAmounts(tester);

    // The blur is around the box that shrinks the text, not inside of it
    final boxes = find.descendant(
      of: find.byType(CurrencyDisplayer),
      matching: find.byType(FittedBox),
    );
    expect(boxes, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      expect(isBlurred(tester, boxes.at(i)), isTrue);
    }

    await unmount(tester);
  });

  testWidgets('the account picker shows whole balances, hidden if private', (
    tester,
  ) async {
    final card = AccountPickCard(
      const AccountPickPayload(
        accounts: [
          AccountPickItem(
            id: 'a',
            name: 'Banco',
            initial: 'B',
            tileColor: Colors.indigo,
            balance: 250000,
            currencyCode: 'VES',
          ),
          AccountPickItem(
            id: 'b',
            name: 'Efectivo',
            initial: 'E',
            tileColor: Colors.teal,
            balance: 120.5,
            currencyCode: 'USD',
          ),
        ],
      ),
      onTap: (_) {},
    );
    final balance = find.text('Bs 250000.00');

    // Two per row, and one per row with big text
    for (final textScale in [1.0, 1.3]) {
      await showNarrow(tester, card, textScale: textScale);

      expect(isCut(tester, balance), isFalse);
      expect(isBlurred(tester, balance), isFalse);
    }

    await hideAmounts(tester);

    expect(isBlurred(tester, balance), isTrue);

    await unmount(tester);
  });

  testWidgets('the empty chat fits long names and big amounts', (tester) async {
    await tester.runAsync(() async {
      await db
          .into(db.categories)
          .insertOnConflictUpdate(
            const CategoryInDB(
              id: 'category',
              name: _longName,
              iconId: 'wallet',
              color: '4385be',
              type: CategoryType.B,
              displayOrder: 0,
            ),
          );
      await addAccount('bank', iniValue: 98765432.1);
      await addTransaction(
        'expense',
        -1234567.89,
        account: 'bank',
        date: DateTime.now(),
      );
    });

    // Anything that does not fit would make the test fail
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      wrapWithApp(ChatEmptyState(onSuggestionTap: (_) {}), textScale: 1.3),
    );
    await settle(tester, 12);

    expect(find.textContaining(_longName), findsOneWidget);
    expect(isCut(tester, find.text('¿Dónde se fue mi dinero?')), isFalse);
    for (final amount in ['1,234,567', '97,530,864']) {
      final text = find.textContaining(amount);

      expect(isCut(tester, text), isFalse);
      expect(tester.getRect(text).right, lessThanOrEqualTo(360));
    }

    await unmount(tester);
  });

  testWidgets('the picker keeps its columns aligned and the names whole', (
    tester,
  ) async {
    const names = ['Ropa', 'Salud', 'Hogar', 'Familia/Regalos', 'Transporte'];
    await tester.runAsync(() async {
      await db.delete(db.categories).go();
      for (final (i, name) in names.indexed) {
        await db
            .into(db.categories)
            .insert(
              CategoryInDB(
                id: name,
                name: name,
                iconId: 'wallet',
                color: '4385be',
                type: CategoryType.E,
                displayOrder: i,
              ),
            );
      }
    });

    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Three columns, and two with big text
    for (final (textScale, columns) in [(1.0, 3), (1.3, 2)]) {
      await tester.pumpWidget(
        wrapWithApp(
          CategoryPicker(
            selectedCategory: null,
            categoryType: const [CategoryType.E],
          ),
          textScale: textScale,
        ),
      );
      await settle(tester, 12);

      final centers = <double>{};
      for (final name in names) {
        final text = find.text(name);
        final paragraph = tester.renderObject<RenderParagraph>(text);

        // Not cut, and at the size of the user
        expect(paragraph.didExceedMaxLines, isFalse, reason: name);
        expect(
          tester.getRect(text).width,
          moreOrLessEquals(paragraph.size.width),
        );
        // A single word is in one line
        if (!name.contains('/')) {
          expect(
            paragraph.size.width,
            greaterThanOrEqualTo(
              paragraph.getMaxIntrinsicWidth(double.infinity),
            ),
          );
        }
        centers.add(tester.getCenter(text).dx.roundToDouble());
      }
      expect(centers, hasLength(columns));
    }

    await unmount(tester);
  });
}
