import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/categories/selectors/category_picker.dart';
import 'package:nitido/app/transactions/transactions.page.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_tile.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../support/app_database.dart';
import '../support/app_pages_widgets.dart';

void main() {
  useAppDatabase();

  final service = TransactionService.instance;

  setUp(() async {
    await addAccount('a');
    await addAccount('b');
    await db
        .into(db.categories)
        .insertOnConflictUpdate(
          const CategoryInDB(
            id: 'new',
            name: 'new category',
            iconId: 'wallet',
            color: '4385be',
            type: CategoryType.B,
            displayOrder: 0,
          ),
        );
  });

  Future<Map<String, String?>> categories() async => {
    for (final transaction in await db.select(db.transactions).get())
      transaction.id: transaction.categoryID,
  };

  group('several transactions at once', () {
    setUp(() async {
      await addTransaction('1', -10, account: 'a');
      await addTransaction('2', -20, account: 'a');
      await addTransaction('transfer', 30, account: 'a', to: 'b');
    });

    test('change all of them, or none', () async {
      await expectLater(
        service.updateTransactions([
          '1',
          '2',
          'transfer',
        ], const TransactionsCompanion(categoryID: Value('new'))),
        throwsA(anything),
      );
      expect(await categories(), {
        '1': 'category',
        '2': 'category',
        'transfer': null,
      });

      await service.updateTransactions([
        '1',
        'transfer',
      ], const TransactionsCompanion(status: Value(TransactionStatus.voided)));
      expect(
        {
          for (final transaction in await db.select(db.transactions).get())
            transaction.id: transaction.status,
        },
        {
          '1': TransactionStatus.voided,
          '2': TransactionStatus.reconciled,
          'transfer': TransactionStatus.voided,
        },
      );
    });

    testWidgets('a new category skips the transfers', (tester) async {
      await pumpApp(tester, const TransactionsPage());

      Finder tile(String id) => find.byWidgetPredicate(
        (w) => w is TransactionListTile && w.transaction.id == id,
      );
      await tester.longPress(tile('1'));
      await tester.pump();
      for (final id in ['2', 'transfer']) {
        await tester.tap(tile(id));
        await tester.pump();
      }
      expect(
        find.text(t.transaction.list.selected_short(n: 3)),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.more_vert).first);
      await settle(tester);
      await tester.tap(find.text(t.ui_actions.edit).last);
      await settle(tester);
      await tester.tap(find.text(t.transaction.list.bulk_edit.categories));
      await settle(tester);

      final category = await real(
        tester,
        () async =>
            (await CategoryService.instance.getCategoryById('new').first)!,
      );
      Navigator.of(tester.element(find.byType(CategoryPicker))).pop(category);
      await settle(tester);

      expect(await real(tester, categories), {
        '1': 'new',
        '2': 'new',
        'transfer': null,
      });
      expect(
        find.text(t.transaction.edit_multiple_success(x: 2)),
        findsOneWidget,
      );
      expect(
        find.text(t.transaction.list.bulk_edit.transfers_skipped(n: 1)),
        findsOneWidget,
      );
      // The selection is over
      expect(find.text(t.transaction.list.selected_short(n: 3)), findsNothing);

      await closeApp(tester);
    });
  });

  test('a transfer needs two accounts', () async {
    final transfer = await addTransaction('1', 10, account: 'a', to: 'b');

    await expectLater(
      service.insertTransaction(
        transfer.copyWith(id: '2', receivingAccountID: const Value('a')),
      ),
      throwsArgumentError,
    );
    expect(await db.select(db.transactions).get(), hasLength(1));
  });

  test('the filter by amount includes those without a saved rate', () async {
    await addAccount('bolivars', currency: 'VES');
    await addRate(500);
    await addTransaction('80 USD', -40000, account: 'bolivars');

    Future<int> count({double? min, double? max}) => service
        .countTransactions(
          filters: TransactionFilterSet(minValue: min, maxValue: max),
        )
        .first;

    expect(await count(min: 10), 1);
    expect(await count(max: 100), 1);
    expect(await count(min: 90), 0);
    expect(await count(max: 70), 0);
  });

  test('the filter by amount ignores a rate toward another currency', () async {
    await addAccount('bolivars', currency: 'VES');
    await addRate(500);
    // Saved while the bolivar was the preferred one: 1 Bs = 1 Bs
    await addTransaction(
      '80 USD',
      -40000,
      account: 'bolivars',
      rateApplied: 1,
      rateCurrency: 'VES',
    );

    expect(
      await service
          .countTransactions(filters: const TransactionFilterSet(maxValue: 100))
          .first,
      1,
    );
  });
}
