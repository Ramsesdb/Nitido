import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/categories/form/category_form_functions.dart';
import 'package:nitido/app/categories/selectors/category_picker.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/services/user-setting/default_transaction_values.service.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../support/app_database.dart';
import '../support/app_pages_widgets.dart';

void main() {
  useAppDatabase();

  final service = CategoryService.instance;

  Future<void> addCategory(String id, {String? parent}) => db
      .into(db.categories)
      .insert(
        CategoryInDB(
          id: id,
          name: id,
          iconId: 'wallet',
          color: parent == null ? '4385be' : null,
          type: parent == null ? CategoryType.E : null,
          parentCategoryID: parent,
          displayOrder: 0,
        ),
      );

  Future<void> addExpense(String id, String category) async {
    final transaction = await addTransaction(id, -10, account: 'account');
    await db
        .update(db.transactions)
        .replace(transaction.copyWith(categoryID: Value(category)));
  }

  setUp(() async {
    await db.delete(db.pendingImports).go();
    await db.delete(db.transactionFilterSets).go();
    await (db.delete(
          db.categories,
        )..where((c) => c.id.isIn(['food', 'fruit', 'fish', 'shop', 'market'])))
        .go();

    await addAccount('account');
    await addCategory('food');
    await addCategory('fruit', parent: 'food');
    await addCategory('fish', parent: 'food');
    await addCategory('shop');
    await addCategory('market', parent: 'shop');
    await addExpense('1', 'food');
    await addExpense('2', 'food');
    await addExpense('3', 'fruit');
  });

  Future<Map<String, String?>> categoryOfTransactions() async => {
    for (final transaction in await db.select(db.transactions).get())
      transaction.id: transaction.categoryID,
  };

  Future<Map<String, String?>> parents() async => {
    for (final category in await db.select(db.categories).get())
      category.id: category.parentCategoryID,
  };

  test('moves the transactions and the subcategories', () async {
    await service.mergeCategory(fromId: 'food', toId: 'shop');

    expect(await categoryOfTransactions(), {
      '1': 'shop',
      '2': 'shop',
      '3': 'fruit',
    });
    expect(await parents(), isNot(contains('food')));
    expect(await parents(), containsPair('fruit', 'shop'));
    expect(await parents(), containsPair('fish', 'shop'));
  });

  test('a subcategory can receive a category with subcategories', () async {
    await service.mergeCategory(fromId: 'food', toId: 'market');

    expect(await categoryOfTransactions(), {
      '1': 'market',
      '2': 'market',
      '3': 'fruit',
    });
    expect(await parents(), containsPair('fruit', 'shop'));
  });

  test('a subcategory can be merged into its parent', () async {
    await service.mergeCategory(fromId: 'fruit', toId: 'food');

    expect(await categoryOfTransactions(), {
      '1': 'food',
      '2': 'food',
      '3': 'food',
    });
  });

  test('moves the filters, the pending imports and the default', () async {
    for (final (id, categories) in [
      ('one', ['food', 'fruit']),
      ('both', ['shop', 'food']),
      ('other', ['fruit']),
    ]) {
      await db
          .into(db.transactionFilterSets)
          .insert(
            TransactionFilterSet(categoriesIds: categories).toDBModel(id: id),
          );
    }
    await db
        .into(db.pendingImports)
        .insert(
          PendingImportsCompanion.insert(
            id: 'pending',
            amount: 10,
            currencyId: 'USD',
            date: DateTime(2026),
            type: 'E',
            rawText: '',
            channel: 'notification',
            proposedCategoryId: const Value('food'),
          ),
        );
    await DefaultTransactionValuesService.instance.updateValues(
      const DefaultTransactionValues(
        categoryId: 'food',
        rawStatus: 'pending',
        tagIds: ['tag'],
      ),
    );

    await service.mergeCategory(fromId: 'food', toId: 'shop');

    expect(
      {
        for (final filter in await db.select(db.transactionFilterSets).get())
          filter.id: filter.categoriesIds,
      },
      {
        'one': ['shop', 'fruit'],
        'both': ['shop'],
        'other': ['fruit'],
      },
    );
    expect(
      (await db.select(db.pendingImports).getSingle()).proposedCategoryId,
      'shop',
    );
    expect(
      (await DefaultTransactionValuesService.instance.getValues().first)
          .toJson(),
      {
        'category': 'shop',
        'status': 'pending',
        'tags': ['tag'],
      },
    );
  });

  for (final destiny in ['food', 'fruit', 'unknown']) {
    test('nothing changes when the destiny is not valid: $destiny', () async {
      final before = (await categoryOfTransactions(), await parents());

      await expectLater(
        service.mergeCategory(fromId: 'food', toId: destiny),
        throwsA(anything),
      );

      expect(await categoryOfTransactions(), before.$1);
      expect(await parents(), before.$2);
    });
  }

  testWidgets('from the category page', (tester) async {
    late BuildContext pageContext;
    await pumpApp(
      tester,
      Builder(
        builder: (context) {
          pageContext = context;
          return const SizedBox();
        },
      ),
    );
    final (food, shop) = await real(
      tester,
      () async => (
        (await service.getCategoryById('food').first)!,
        (await service.getCategoryById('shop').first)!,
      ),
    );

    CategoryFormFunctions.mergeCategory(pageContext, food);
    await settle(tester);
    Navigator.of(tester.element(find.byType(CategoryPicker))).pop(shop);
    await settle(tester);

    // The one of the subcategory is not moved
    final plainText = RegExp('<[^>]*>');
    expect(
      find.textContaining(
        t.categories
            .merge_warning1(x: 2, from: 'food', destiny: 'shop')
            .replaceAll(plainText, ''),
        findRichText: true,
      ),
      findsOneWidget,
    );
    await tester.tap(find.byType(TextButton).last);
    await settleUntil(
      tester,
      () => find.text(t.categories.merge_success).evaluate().isNotEmpty,
    );

    expect(find.text(t.categories.merge_success), findsOneWidget);
    expect(await real(tester, categoryOfTransactions), {
      '1': 'shop',
      '2': 'shop',
      '3': 'fruit',
    });

    await closeApp(tester);
  });

  testWidgets('the excluded subcategories can not be chosen', (tester) async {
    final market = await real(
      tester,
      () async => (await service.getCategoryById('market').first)!,
    );
    final fish = await real(
      tester,
      () async => (await service.getCategoryById('fish').first)!,
    );

    Future<void> open(Category selected) => pumpApp(
      tester,
      CategoryPicker(
        selectedCategory: selected,
        categoryType: const [CategoryType.E],
        excludeCategoriesWithId: const ['fruit', 'market'],
      ),
    );

    await open(fish);
    expect(find.widgetWithText(ChoiceChip, 'fish'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'fruit'), findsNothing);
    await closeApp(tester);

    await open(market);
    expect(find.widgetWithText(ChoiceChip, 'market'), findsNothing);
    await closeApp(tester);
  });
}
