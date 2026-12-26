import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/services/ai/tools/ai_tool.dart';
import 'package:nitido/core/services/ai/tools/ai_tool_registry.dart';
import 'package:nitido/core/services/ai/tools/impl/create_transaction_tool.dart';
import 'package:nitido/core/services/ai/tools/impl/create_transfer_tool.dart';

import '../../../../support/app_database.dart';
import '../../../../support/hidden_mode.dart';

void main() {
  useAppDatabase();
  setUpAll(enableHiddenMode);

  final registry = AiToolRegistry([
    CreateTransactionTool(execMode: AiToolExecMode.commit),
    CreateTransferTool(),
  ]);

  Future<AiToolResult> create(Map<String, dynamic> args) => registry.dispatch(
    'create_transaction',
    {'amount': 20, 'type': 'expense', ...args},
  );

  Future<AiToolResult> transfer(Map<String, dynamic> args) =>
      registry.dispatch('create_transfer', {'amount': 50, ...args});

  Future<List<TransactionInDB>> saved() => db.select(db.transactions).get();

  Future<double> moneyOf(String id) => AccountService.instance
      .getAccountsMoney(accountIds: [id], convertToPreferredCurrency: false)
      .first;

  Future<void> addCategory(String id, CategoryType type) => db
      .into(db.categories)
      .insertOnConflictUpdate(
        CategoryInDB(
          id: id,
          name: 'name of $id',
          iconId: 'wallet',
          color: '4385be',
          type: type,
          displayOrder: 5,
        ),
      );

  String codeOf(AiToolResult result) => (result as AiToolResultError).code;

  setUp(HiddenModeService.instance.unlockWithBiometric);

  group('create_transaction', () {
    test(
      'converts to the currency of the account that the user said',
      () async {
        await addAccount('bs', currency: 'VES');
        await addAccount('usd');
        await addRate(400);

        final result = await create({'accountId': 'bs', 'currency': 'USD'});

        expect(result, isA<AiToolResultOk>(), reason: result.toModelJson());
        final transaction = (await saved()).single;
        expect(transaction.accountID, 'bs');
        expect(transaction.value, -8000);
      },
    );

    test('without a rate it asks, and never saves the same number', () async {
      await addAccount('bs', currency: 'VES');

      final result = await create({'currency': 'EUR'});

      expect(codeOf(result), 'missing_rate');
      expect(await saved(), isEmpty);
    });

    test('without an account it takes one in the said currency, but never a '
        'savings one', () async {
      await addAccount('bs', currency: 'VES');
      await addAccount('savings', type: AccountType.saving);
      await addAccount('usd');

      await create({'currency': 'USD'});

      expect((await saved()).single.accountID, 'usd');
    });

    test('rejects a savings, closed or unknown account', () async {
      await addAccount('usd');
      await addAccount('savings', type: AccountType.saving);
      await addAccount('closed');
      await (db.update(db.accounts)..where((a) => a.id.equals('closed'))).write(
        AccountsCompanion(closingDate: Value(DateTime(2024))),
      );

      for (final id in ['savings', 'closed', 'unknown']) {
        expect(codeOf(await create({'accountId': id})), 'account_not_found');
      }
      expect(await saved(), isEmpty);
    });

    test('keeps a date of more than 7 days ago', () async {
      await addAccount('usd');
      final day = DateTime.now().subtract(const Duration(days: 20));

      await create({'date': day.toIso8601String().substring(0, 10)});

      expect(
        (await saved()).single.date,
        DateTime(day.year, day.month, day.day),
      );
    });

    test('a date with a Z is still a local one', () async {
      await addAccount('usd');

      await create({'date': '2024-03-01T00:00:00Z'});

      expect((await saved()).single.date, DateTime(2024, 3));
    });

    test(
      'accepts today in an account opened today, but no day before',
      () async {
        await addAccount('usd', date: DateTime.now());
        String day(DateTime date) => date.toIso8601String().substring(0, 10);
        final now = DateTime.now();

        expect(
          codeOf(
            await create({
              'date': day(DateTime(now.year, now.month, now.day - 1)),
            }),
          ),
          'date_before_account',
        );
        expect(await create({'date': day(now)}), isA<AiToolResultOk>());
      },
    );

    test('an unreadable date is an error', () async {
      await addAccount('usd');

      expect(codeOf(await create({'date': 'the other day'})), 'invalid_date');
      expect(await saved(), isEmpty);
    });

    test('without a category it uses the one for the rest', () async {
      await addAccount('usd');
      final categories = await db.select(db.categories).get();
      expect(categories.map((c) => c.id), contains('C19'));

      await create({});
      await create({'type': 'income'});

      expect(
        (await saved()).map((t) => t.categoryID),
        unorderedEquals(['C19', 'C03']),
      );
    });

    test(
      'rejects a category of the other type, or that does not exist',
      () async {
        await addAccount('usd');
        await addCategory('incomes', CategoryType.I);

        expect(
          codeOf(await create({'categoryId': 'incomes'})),
          'invalid_category',
        );
        expect(
          codeOf(await create({'categoryId': 'made-up'})),
          'invalid_category',
        );
        expect(await saved(), isEmpty);
      },
    );

    test('nothing is saved until the draft is committed, and then it is the '
        'same', () async {
      await addAccount('usd');

      final resolved = await registry.resolve('create_transaction', {
        'amount': 20,
        'type': 'expense',
        'title': 'Taxi',
      });
      final draft = (resolved as AiToolResultDraft).draft;
      expect(await saved(), isEmpty);

      await registry.commit('create_transaction', draft);
      final transaction = (await saved()).single;
      expect(transaction.id, draft.transaction.id);
      expect(transaction.title, 'Taxi');
      expect(transaction.value, -20);
    });

    test('a proposal has a category that exists and a date of today', () async {
      await addAccount('bs', currency: 'VES');

      final result = await CreateTransactionTool().execute({
        'amount': 20,
        'type': 'expense',
        'categoryId': 'made-up',
        'currency': 'USD',
        'date': '2024-06-07',
      });

      final proposal = (result as AiToolResultProposal).proposal;
      expect(proposal.proposedCategoryId, 'C19');
      expect(proposal.currencyId, 'USD');
      expect(proposal.amount, 20);
      expect(DateTime.now().difference(proposal.date).inMinutes, 0);
    });

    test('a proposal replaces an account that can not be used, and keeps its '
        'currency', () async {
      await addAccount('bs', currency: 'VES');
      await addAccount('savings', type: AccountType.saving);
      Future<(String?, String)> proposal(Map<String, dynamic> args) async {
        final result = await CreateTransactionTool().execute({
          'amount': 20,
          'type': 'expense',
          ...args,
        });
        final AiToolResultProposal(:proposal) = result as AiToolResultProposal;
        return (proposal.accountId, proposal.currencyId);
      }

      const savings = {'accountId': 'savings'};
      expect(await proposal({...savings, 'currency': 'USD'}), ('bs', 'USD'));
      expect(await proposal(savings), ('bs', 'USD'));
      expect(await proposal({'accountId': 'made-up'}), ('bs', ''));

      await addAccount('usd');
      expect(await proposal(savings), ('usd', 'USD'));

      HiddenModeService.instance.lock();
      expect(await proposal(savings), ('bs', ''));
    });

    test('today is never pending, although its hour has not come', () async {
      await addAccount('usd');
      final now = DateTime.now();

      for (final date in [
        DateTime(now.year, now.month, now.day),
        DateTime(now.year, now.month, now.day, 23, 59, 59),
        DateTime(now.year, now.month, now.day + 2),
      ]) {
        await create({'date': date.toIso8601String()});
      }

      expect((await saved()).map((t) => t.status), [
        TransactionStatus.reconciled,
        TransactionStatus.reconciled,
        TransactionStatus.pending,
      ]);
    });
  });

  group('create_transfer', () {
    test('takes the money out of the origin', () async {
      await addAccount('a', iniValue: 100);
      await addAccount('b');

      final result = await transfer({'fromAccountId': 'a', 'toAccountId': 'b'});

      expect(result, isA<AiToolResultOk>(), reason: result.toModelJson());
      expect(await moneyOf('a'), 50);
      expect(await moneyOf('b'), 50);
    });

    test('converts when the currencies are different', () async {
      await addAccount('usd', iniValue: 100);
      await addAccount('bs', currency: 'VES');
      const accounts = {'fromAccountId': 'usd', 'toAccountId': 'bs'};

      expect(codeOf(await transfer(accounts)), 'missing_rate');
      expect(await saved(), isEmpty);

      await addRate(400);
      await transfer(accounts);
      expect(await moneyOf('usd'), 50);
      expect(await moneyOf('bs'), 20000);

      await transfer({...accounts, 'valueInDestiny': 19000});
      expect(await moneyOf('bs'), 39000);
    });
  });

  group('with Hidden Mode locked', () {
    setUp(() async {
      await addAccount('usd', iniValue: 100);
      await addAccount('secret', type: AccountType.saving);
      HiddenModeService.instance.lock();
    });

    test('a transfer can not touch a hidden account', () async {
      final result = await transfer({
        'fromAccountId': 'usd',
        'toAccountId': 'secret',
      });

      expect(codeOf(result), 'account_not_found');
      expect(await saved(), isEmpty);

      HiddenModeService.instance.unlockWithBiometric();
      await transfer({'fromAccountId': 'usd', 'toAccountId': 'secret'});
      expect(await saved(), hasLength(1));
    });
  });
}
