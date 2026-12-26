import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';

import '../../../support/app_database.dart';

void main() {
  useAppDatabase();

  final service = TransactionService.instance;

  Future<MoneyTransaction?> read(String id) =>
      service.getTransactionById(id).first;

  Future<List<TransactionInDB>> payments() => (db.select(
    db.transactions,
  )..where((t) => t.intervalPeriod.isNull())).get();

  setUp(() => addAccount('a', iniValue: 1000));

  group('the dates of the payments', () {
    Future<List<DateTime>> next(DateTime from, Periodicity period) async {
      await db.delete(db.transactions).go();
      await addTransaction(
        'rule',
        -1,
        account: 'a',
        date: from,
        repeatEach: period,
      );

      return (await read('rule'))!.getNextDatesOfRecurrency(limit: 4);
    }

    test('of the end of the month do not skip the short ones', () async {
      expect(await next(DateTime(2026, 12, 31), Periodicity.month), [
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 31),
        DateTime(2027, 2, 28),
        DateTime(2027, 3, 31),
      ]);
    });

    test(
      'of February 29 fall on the 28 when the year is not a leap one',
      () async {
        expect(await next(DateTime(2028, 2, 29), Periodicity.year), [
          DateTime(2028, 2, 29),
          DateTime(2029, 2, 28),
          DateTime(2030, 2, 28),
          DateTime(2031, 2, 28),
        ]);
      },
    );

    // The screen let it be typed, and the next date was always the same one
    test('of a rule every 0 months are one month apart', () async {
      await addTransaction(
        'rule',
        -1,
        account: 'a',
        date: DateTime(2026, 6, 5),
        repeatEach: Periodicity.month,
      );
      await db
          .update(db.transactions)
          .write(const TransactionsCompanion(intervalEach: Value(0)));

      expect((await read('rule'))!.getNextDatesOfRecurrency(limit: 3), [
        DateTime(2026, 6, 5),
        DateTime(2026, 7, 5),
        DateTime(2026, 8, 5),
      ]);
    });

    test('keep the time', () async {
      expect(await next(DateTime(2026, 6, 5, 9, 30), Periodicity.week), [
        DateTime(2026, 6, 5, 9, 30),
        DateTime(2026, 6, 12, 9, 30),
        DateTime(2026, 6, 19, 9, 30),
        DateTime(2026, 6, 26, 9, 30),
      ]);
    });
  });

  group('accepting a payment', () {
    final today = DateTime.now();

    Future<void> addTag(String transactionId) async {
      await db
          .into(db.tags)
          .insertOnConflictUpdate(
            const TagInDB(
              id: 'tag',
              name: 'tag',
              color: '4385be',
              displayOrder: 0,
            ),
          );
      await db
          .into(db.transactionTags)
          .insert(TransactionTag(transactionID: transactionId, tagID: 'tag'));
    }

    test('creates it, and moves the rule to the following one', () async {
      await addTransaction(
        'rule',
        -300,
        account: 'a',
        date: DateTime(2026, 1, 31),
        repeatEach: Periodicity.month,
        remainingTransactions: 3,
      );
      await addTag('rule');

      await service.acceptNextPayment((await read('rule'))!, date: today);

      final payment = (await payments()).single;
      expect(payment.value, -300);
      expect(payment.intervalEach, isNull);
      expect(payment.remainingTransactions, isNull);
      expect(payment.createdAt.year, today.year);
      expect((await read(payment.id))!.tags.map((tag) => tag.id), ['tag']);

      final rule = (await read('rule'))!;
      expect(rule.date, DateTime(2026, 2, 28));
      expect(rule.recurrentInfo.ruleRecurrentLimit!.remainingIterations, 2);
      expect(rule.tags.map((tag) => tag.id), ['tag']);
    });

    test('deletes the rule after the last one, but keeps its tags', () async {
      await addTransaction(
        'rule',
        -300,
        account: 'a',
        date: DateTime(2026, 1, 31),
        repeatEach: Periodicity.month,
        remainingTransactions: 1,
      );
      await addTag('rule');

      await service.acceptNextPayment((await read('rule'))!, date: today);

      expect(await read('rule'), isNull);

      final payment = (await payments()).single;
      expect((await read(payment.id))!.tags.map((tag) => tag.id), ['tag']);
    });

    test('uses the rate of the day of the payment', () async {
      await addAccount('ves', currency: 'VES');
      await addRate(40, date: DateTime(2026, 1, 1));
      await addRate(50);
      await addTransaction(
        'rule',
        -1000,
        account: 'ves',
        date: DateTime(2026, 1, 31),
        repeatEach: Periodicity.month,
        rateApplied: 1 / 40,
        rateSource: 'bcv',
      );

      await service.acceptNextPayment((await read('rule'))!, date: today);

      final payment = (await payments()).single;
      expect(payment.exchangeRateApplied, closeTo(1 / 50, 1e-9));
      expect(payment.exchangeRateSource, 'bcv');
    });

    test('recalculates what the other account receives', () async {
      await addAccount('ves', currency: 'VES');
      await addRate(50);
      await addTransaction(
        'rule',
        10,
        account: 'a',
        to: 'ves',
        valueInDestiny: 400,
        date: DateTime(2026, 1, 31),
        repeatEach: Periodicity.month,
        rateApplied: 40,
        rateSource: 'bcv',
      );

      await service.acceptNextPayment((await read('rule'))!, date: today);

      final payment = (await payments()).single;
      expect(payment.valueInDestiny, 500);
      expect(payment.exchangeRateApplied, closeTo(50, 1e-9));
    });

    test('keeps the rate that the user typed', () async {
      await addAccount('ves', currency: 'VES');
      await addRate(50);
      await addTransaction(
        'pending',
        10,
        account: 'a',
        to: 'ves',
        valueInDestiny: 450,
        rateApplied: 45,
        rateSource: 'manual',
        status: TransactionStatus.pending,
      );

      await service.acceptPendingTransaction(
        (await read('pending'))!,
        date: today,
      );

      final payment = (await payments()).single;
      expect(payment.id, 'pending');
      expect(payment.status, isNull);
      expect(payment.valueInDestiny, 450);
      expect(payment.exchangeRateApplied, 45);
    });
  });
}
