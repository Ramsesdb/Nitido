import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/services/finance_health_service.dart';

import '../../support/app_database.dart';

void main() {
  useAppDatabase();

  final now = DateTime.now();

  Future<double?> months([
    TransactionFilterSet filters = const TransactionFilterSet(),
  ]) => FinanceHealthService().getMonthsWithoutIncome(filters: filters).first;

  Future<double?> savings() => FinanceHealthService()
      .getSavingPercentage(filters: const TransactionFilterSet())
      .first;

  double score(double? percentage) => FinanceHealthData(
    monthsWithoutIncome: 0,
    savingsPercentage: percentage,
  ).savingPercentageScore.weightedValue!;

  test('saving nothing, or almost nothing, does not give points', () {
    expect(score(0), 0);
    expect(score(5), 0);
    expect(score(20), closeTo(44.24, 0.1));
    expect(score(100), inInclusiveRange(48, 50));
  });

  test('without income the savings can not be measured', () async {
    await addAccount('a', iniValue: 1000);
    await addTransaction('e', -10, account: 'a');

    expect(await savings(), isNull);
    expect(
      const FinanceHealthData(
        monthsWithoutIncome: 5,
        savingsPercentage: null,
      ).healthyScore,
      isNull,
    );

    for (var i = 0; i < 9; i++) {
      await addTransaction('e$i', -10, account: 'a');
    }
    expect(await savings(), 0);

    await addTransaction('i', 200, account: 'a');
    expect(await savings(), 50);
  });

  test('all time starts with the data of the user', () async {
    await addAccount(
      'a',
      iniValue: 1000,
      date: now.subtract(const Duration(days: 60)),
    );
    for (var i = 0; i < 4; i++) {
      await addTransaction(
        'e$i',
        -100,
        account: 'a',
        date: now.subtract(Duration(days: 59 - i * 19)),
      );
    }

    // 200 each month, and there are 600 left
    expect(await months(), closeTo(3, 0.1));
  });

  test('the days that have not come yet do not count', () async {
    await addAccount('a', iniValue: 1000);
    for (var i = 0; i < 30; i++) {
      await addTransaction(
        'e$i',
        -10,
        account: 'a',
        date: now.subtract(Duration(days: i, minutes: 5)),
      );
    }

    // 300 each month, and there are 700 left
    expect(
      await months(
        TransactionFilterSet(
          minDate: now.subtract(const Duration(days: 4)),
          maxDate: now.add(const Duration(days: 26)),
        ),
      ),
      closeTo(2.33, 0.1),
    );
  });

  test('a finished period uses its own dates', () async {
    await addAccount('a', iniValue: 1000);
    for (var i = 0; i < 4; i++) {
      await addTransaction(
        'e$i',
        -100,
        account: 'a',
        date: DateTime(2025, 1, 5 + i),
      );
    }
    await addTransaction('later', -500, account: 'a');

    expect(
      await months(
        TransactionFilterSet(
          minDate: DateTime(2025),
          maxDate: DateTime(2025, 3),
        ),
      ),
      closeTo(600 / (400 / 59 * 30), 0.01),
    );
  });

  test('voided transactions are not enough data', () async {
    await addAccount('a', iniValue: 1000);
    await addTransaction('e', -100, account: 'a');
    for (var i = 0; i < 4; i++) {
      await addTransaction(
        'v$i',
        -100,
        account: 'a',
        status: TransactionStatus.voided,
      );
    }

    expect(await months(), isNull);
  });
}
