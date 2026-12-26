import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/chat/models/chat_card_dispatcher.dart';
import 'package:nitido/app/chat/models/chat_card_payload.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/services/ai/tools/ai_tool.dart';
import 'package:nitido/core/services/ai/tools/impl/get_balance_tool.dart';
import 'package:nitido/core/services/ai/tools/impl/get_budgets_tool.dart';
import 'package:nitido/core/services/ai/tools/impl/get_stats_by_category_tool.dart';
import 'package:nitido/core/services/ai/tools/impl/list_transactions_tool.dart';

import '../../../../support/app_database.dart';
import '../../../../support/hidden_mode.dart';

Map<String, dynamic> dataOf(AiToolResult result) =>
    (jsonDecode(result.toModelJson()) as Map)['data'] as Map<String, dynamic>;

String day(DateTime date) => date.toIso8601String().substring(0, 10);

void main() {
  useAppDatabase();
  setUpAll(enableHiddenMode);

  setUp(HiddenModeService.instance.unlockWithBiometric);

  group('get_balance', () {
    Future<ChatCardPayload?> cardOf(AiToolResult result) =>
        const ChatCardDispatcher().fromToolResult(
          toolName: 'get_balance',
          args: const {},
          rawJson: result.toModelJson(),
        );

    test('every amount goes with its currency', () async {
      await addAccount('bs', currency: 'VES', iniValue: 40000);
      await addAccount('usd', iniValue: 50);
      await addRate(400);

      final one = dataOf(await GetBalanceTool().execute({'accountId': 'bs'}));
      expect(one['balance'], 40000);
      expect(one['currency'], 'VES');
      expect(one['convertedBalance'], closeTo(100, 1e-6));
      expect(one['convertedCurrency'], 'USD');

      final result = await GetBalanceTool().execute({});
      expect(dataOf(result)['total'], closeTo(150, 1e-6));
      expect(dataOf(result)['totalCurrency'], 'USD');

      final card = await cardOf(result) as BalancePayload;
      expect(card.currency.code, 'USD');
      expect(card.breakdown!.map((r) => (r.currency.code, r.amount)), [
        ('VES', 40000),
        ('USD', 50),
      ]);
      expect(card.breakdown!.first.percent, closeTo(2 / 3, 1e-6));
    });

    test('without converting there is no total', () async {
      await addAccount('bs', currency: 'VES', iniValue: 40000);
      await addAccount('usd', iniValue: 50);

      final data = dataOf(
        await GetBalanceTool().execute({'convertToPreferredCurrency': false}),
      );

      expect(data.containsKey('total'), isFalse);
    });

    test(
      'an account without a rate is out of the total, and it says so',
      () async {
        await addAccount('bs', currency: 'VES', iniValue: 40000);
        await addAccount('usd', iniValue: 50);

        final result = await GetBalanceTool().execute({});

        expect(dataOf(result)['total'], 50);
        expect(dataOf(result)['currenciesWithoutRate'], ['VES']);
        final card = await cardOf(result) as BalancePayload;
        expect(card.breakdown!.last.currency.code, 'VES');
        expect(card.breakdown!.last.percent, isNull);
      },
    );
  });

  group('get_stats_by_category', () {
    Future<Map<String, dynamic>> stats(
      DateTime from,
      DateTime to, [
      String type = 'expense',
    ]) async => dataOf(
      await GetStatsByCategoryTool().execute({
        'fromDate': day(from),
        'toDate': day(to),
        'type': type,
      }),
    );

    final from = DateTime(2025, 3);
    final to = DateTime(2025, 3, 31);
    final date = DateTime(2025, 3, 10, 12);

    setUp(() async {
      await addAccount('usd');
      await addAccount('bs', currency: 'VES');
      await addTransaction('normal', -80, account: 'usd', date: date);
    });

    test('counts the same as the statistics', () async {
      for (final status in [
        TransactionStatus.voided,
        TransactionStatus.pending,
      ]) {
        await addTransaction(
          status.name,
          -500,
          account: 'usd',
          date: date,
          status: status,
        );
      }
      await addTransaction(
        'rule',
        -7,
        account: 'usd',
        date: date,
        repeatEach: Periodicity.month,
      );
      // A refund
      await addTransaction('refund', 30, account: 'usd', date: date);
      await (db.update(
        db.transactions,
      )..where((t) => t.id.equals('refund'))).write(
        const TransactionsCompanion(type: Value(TransactionType.expense)),
      );

      final inStatistics = await TransactionService.instance
          .getTransactionsValueBalance(
            filters: TransactionFilterSet(
              minDate: from,
              maxDate: DateTime(2025, 4),
              transactionTypes: const [TransactionType.expense],
            ),
          )
          .first;

      expect(inStatistics, -50);
      expect((await stats(from, to))['total'], 50);
    });

    test('does not add bolivars as dollars without a rate', () async {
      await addTransaction('bs', -40000, account: 'bs', date: date);

      final data = await stats(from, to);

      expect(data['total'], 80);
      expect(data['currenciesWithoutRate'], ['VES']);
    });

    test('the last day counts', () async {
      final now = DateTime.now();
      await addTransaction('today', -25, account: 'usd', date: now);

      expect((await stats(DateTime(now.year, now.month), now))['total'], 25);
    });

    test(
      'the card uses the preferred currency and knows the incomes',
      () async {
        await addRate(400);
        await setPreferences(currency: 'VES');
        await addTransaction('salary', 500, account: 'bs', date: date);

        final result = await GetStatsByCategoryTool().execute({
          'fromDate': day(from),
          'toDate': day(to),
          'type': 'income',
        });
        final card =
            await const ChatCardDispatcher().fromToolResult(
                  toolName: 'get_stats_by_category',
                  args: const {},
                  rawJson: result.toModelJson(),
                )
                as ExpensePayload;

        expect(card.total, 500);
        expect(card.currency.code, 'VES');
        expect(card.kickerLabel, 'Ingresos');
      },
    );
  });

  group('with Hidden Mode locked', () {
    setUp(() async {
      await addAccount('visible', iniValue: 10);
      await addAccount('secret', type: AccountType.saving, iniValue: 9999);
      await addTransaction('in-secret', -77, account: 'secret');
      await addTransaction('to-secret', 5, account: 'visible', to: 'secret');
      HiddenModeService.instance.lock();
    });

    test('get_balance', () async {
      expect(
        (await GetBalanceTool().execute({})).toModelJson(),
        allOf(contains('visible'), isNot(contains('secret'))),
      );
      expect(
        await GetBalanceTool().execute({'accountId': 'secret'}),
        isA<AiToolResultError>(),
      );
    });

    test('list_transactions', () async {
      expect(
        (await ListTransactionsTool().execute({})).toModelJson(),
        isNot(contains('secret')),
      );
      expect(
        await ListTransactionsTool().execute({
          'accountIds': ['secret'],
        }),
        isA<AiToolResultError>(),
      );
    });

    test('get_stats_by_category', () async {
      final result = await GetStatsByCategoryTool().execute({
        'fromDate': day(DateTime.now().subtract(const Duration(days: 2))),
        'toDate': day(DateTime.now()),
      });

      expect(dataOf(result)['total'], 0);
    });

    test('get_budgets', () async {
      await db
          .into(db.transactionFilterSets)
          .insert(const TransactionFilterSetInDB(id: 'filter'));
      await db
          .into(db.budgets)
          .insert(
            const BudgetInDB(
              id: 'budget',
              name: 'budget',
              limitAmount: 100,
              intervalPeriod: Periodicity.year,
              filterID: 'filter',
            ),
          );
      addTearDown(() => db.delete(db.budgets).go());
      Future<Object?> used() async =>
          ((dataOf(await GetBudgetsTool().execute({}))['budgets'] as List)
                  .single
              as Map)['used'];

      expect(await used(), 0);
      HiddenModeService.instance.unlockWithBiometric();
      expect(await used(), 77);
    });

    test('get_budgets does not mention the ones of a hidden account', () async {
      await db
          .into(db.transactionFilterSets)
          .insert(
            const TransactionFilterSetInDB(
              id: 'secret-filter',
              accountsIDs: ['secret'],
            ),
          );
      await db
          .into(db.budgets)
          .insert(
            const BudgetInDB(
              id: 'budget',
              name: 'hidden-plan',
              limitAmount: 5000,
              intervalPeriod: Periodicity.year,
              filterID: 'secret-filter',
            ),
          );
      addTearDown(() => db.delete(db.budgets).go());

      expect(
        (await GetBudgetsTool().execute({})).toModelJson(),
        isNot(contains('hidden-plan')),
      );
    });

    test('unlocked, everything is there', () async {
      HiddenModeService.instance.unlockWithBiometric();

      expect(
        (await ListTransactionsTool().execute({})).toModelJson(),
        allOf(contains('in-secret'), contains('to-secret')),
      );
    });
  });
}
