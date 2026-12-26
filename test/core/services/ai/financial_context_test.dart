import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/utils/personal_ve_seeders.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/services/ai/financial_context_builder.dart';

import '../../../support/app_database.dart';
import '../../../support/hidden_mode.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  useAppDatabase();
  setUpAll(enableHiddenMode);

  setUp(HiddenModeService.instance.unlockWithBiometric);

  // The model can only use the ids that it reads here
  for (final (lang, banks) in [
    ('es', ['bdv', 'banesco', 'mercantil', 'binance', 'zelle']),
    ('en', ['bdv']),
  ]) {
    test('has every account and category of a new user in "$lang"', () async {
      binding.platformDispatcher.localeTestValue = Locale(lang);
      binding.platformDispatcher.localesTestValue = [Locale(lang)];
      addTearDown(binding.platformDispatcher.clearAllTestValues);

      await db.delete(db.categories).go();
      await db.delete(db.tags).go();
      await CategoryService.instance.initializeCategories();
      await PersonalVESeeder.seedAll(selectedBankIds: banks);

      final accounts = await db.select(db.accounts).get();
      final categories = await db.select(db.categories).get();
      expect(accounts, isNotEmpty);
      expect(categories, isNotEmpty);

      final context = await FinancialContextBuilder.instance.buildContext();
      for (final account in accounts) {
        expect(context, contains('- ${account.id}: ${account.name}'));
      }
      for (final category in categories) {
        // The subcategories come with the main ones
        if (category.parentCategoryID != null) continue;
        expect(context, contains('- ${category.id}: ${category.name}'));
      }
    });
  }

  test('a long list is cut by lines, and does not hide the others', () async {
    final now = DateTime.now();
    await db.batch((batch) {
      batch.insertAll(db.accounts, [
        for (var i = 0; i < 200; i++)
          AccountInDB(
            id: 'account-with-a-long-id-$i',
            name: 'account $i',
            iniValue: 0,
            date: now,
            type: AccountType.normal,
            iconId: 'wallet',
            displayOrder: i,
            currencyId: 'USD',
          ),
      ]);
    });

    final context = await FinancialContextBuilder.instance.buildContext();

    expect(context, contains(RegExp(r'\n\(y \d+ mas\)\n')));
    expect(
      context
          .split('\n')
          .where((line) => line.startsWith('- account'))
          .every((line) => line.endsWith('(USD)')),
      isTrue,
    );
    expect(context.split('Categorias de ingreso:').last, contains('category'));
  });

  test('does not have the closed accounts, nor the hidden ones', () async {
    await addAccount('open');
    await addAccount('closed');
    await addAccount('secret', type: AccountType.saving);
    await (db.update(db.accounts)..where((a) => a.id.equals('closed'))).write(
      AccountsCompanion(closingDate: Value(DateTime.now())),
    );
    Future<String> context() => FinancialContextBuilder.instance.buildContext();

    expect(
      await context(),
      allOf(
        contains('- open: open (USD)'),
        // The voice can not ask again if it chooses one of these
        contains('- secret: secret (USD, ahorro: solo transferencias)'),
        isNot(contains('closed')),
      ),
    );
    HiddenModeService.instance.lock();
    expect(await context(), isNot(contains('secret')));
  });
}
