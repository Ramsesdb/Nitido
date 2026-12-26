import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/services/ai/budget_prediction_service.dart';

import '../../../support/app_database.dart';

void main() {
  useAppDatabase();

  final now = DateTime.now();
  final thisMonth = DateTime(now.year, now.month);
  final days = DateTime(now.year, now.month + 1, 0).day;

  setUp(() async {
    HiddenModeService.instance.unlockWithBiometric();
    appStateSettings[SettingKey.nexusAiEnabled] = '1';
    appStateSettings[SettingKey.aiBudgetPredictionEnabled] = '1';
    await addAccount('usd');
  });

  Future<BudgetPredictionResult> predict(double limit) async =>
      (await BudgetPredictionService.instance.getPrediction(
        Budget(
          id: 'budget',
          name: 'Food',
          limitAmount: limit,
          intervalPeriod: Periodicity.month,
          trFilters: const TransactionFilterSetInDB(id: 'filter'),
        ),
      ))!;

  test('without previous periods it follows the current pace, with the real '
      'days of the month', () async {
    await addTransaction('now', -100, account: 'usd', date: thisMonth);

    final result = await predict(1);

    expect(result.isFallback, isTrue);
    final expected = 100 / now.day * days * 100;
    expect(result.text, contains('${expected.toStringAsFixed(0)}%'));
  });

  test(
    'with previous periods it uses them for the days that are left',
    () async {
      for (var i = 1; i <= 3; i++) {
        await addTransaction(
          'before $i',
          -100.0 * i,
          account: 'usd',
          date: DateTime(now.year, now.month - i, 10),
        );
      }
      await addTransaction('now', -50, account: 'usd', date: thisMonth);

      final result = await predict(1);

      expect(result.isFallback, isFalse);
      final expected = (50 + 200 * (days - now.day) / days) * 100;
      expect(result.text, contains('${expected.toStringAsFixed(0)}%'));
    },
  );

  test('a new limit or expense changes it at once', () async {
    await addTransaction('now', -50, account: 'usd', date: thisMonth);

    final first = (await predict(100)).text;
    final otherLimit = (await predict(10000)).text;
    await addTransaction('other', -500, account: 'usd', date: thisMonth);
    final otherSpend = (await predict(100)).text;

    expect({first, otherLimit, otherSpend}, hasLength(3));
  });
}
