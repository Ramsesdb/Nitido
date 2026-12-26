import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/budget/budget.dart';
import 'package:nitido/core/models/budget/target_progress_status.enum.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/goal/goal.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';
import 'package:nitido/core/presentation/widgets/targets/visible_targets.dart';

import '../../support/app_database.dart';
import '../../support/hidden_mode.dart';

void main() {
  useAppDatabase();

  final now = DateTime.now();
  DateTime day(int offset, [int hour = 0]) =>
      DateTime(now.year, now.month, now.day + offset, hour);

  Budget budget({int from = -40, int to = -10, List<String>? accounts}) =>
      Budget(
        id: 'budget-$accounts',
        name: 'budget',
        limitAmount: 200,
        startDate: day(from),
        endDate: day(to),
        trFilters: TransactionFilterSetInDB(
          id: 'filter',
          accountsIDs: accounts,
        ),
      );

  Goal goal({
    GoalType type = GoalType.income,
    List<String>? accounts,
    List<String>? categories,
    int? to,
  }) => Goal(
    id: 'goal-$accounts',
    name: 'goal',
    amount: 1000,
    initialAmount: 100,
    startDate: day(-40),
    endDate: to == null ? null : day(to),
    type: type,
    trFilters: TransactionFilterSetInDB(
      id: 'filter',
      accountsIDs: accounts,
      categoriesIds: categories,
    ),
  );

  setUp(() async {
    await addAccount('bank');
    await addAccount('savings', type: AccountType.saving);
  });

  group('the range of a target', () {
    test('a finished budget ignores what comes later', () async {
      await addTransaction('in', -50, account: 'bank', date: day(-20));
      await addTransaction('later', -500, account: 'bank', date: day(-2));

      expect(budget().isPast, isTrue);
      expect(await budget().currentValue.first, 50);
      expect(await budget().getValueOnDate(now).first, 50);
    });

    test('a finished goal ignores what comes later', () async {
      await addTransaction('in', 50, account: 'bank', date: day(-20));
      await addTransaction('later', 500, account: 'bank', date: day(-2));

      expect(await goal(to: -10).currentValue.first, 150);
    });

    test('the chosen last day counts, and the next one does not', () async {
      await addTransaction('last', -30, account: 'bank', date: day(-10, 23));
      await addTransaction('next', -70, account: 'bank', date: day(-9));

      final listed = await TransactionService.instance
          .getTransactions(filters: budget().trFilters)
          .first;

      expect(await budget().currentValue.first, 30);
      expect(listed.map((e) => e.id), ['last']);
      expect(budget(to: 0).isActive, isTrue);
      expect(goal(to: 0).isActive, isTrue);
    });

    test('the future does not count yet', () async {
      await addTransaction('today', -30, account: 'bank');
      await addTransaction('future', -70, account: 'bank', date: day(3));

      expect(await budget(to: 10).currentValue.first, 30);
    });

    test('what is added later appears without asking again', () async {
      final values = budget(to: 10).currentValue.asBroadcastStream();
      final added = expectLater(values, emitsThrough(25));

      await values.first;
      final transaction = await addTransaction(
        't',
        -25,
        account: 'bank',
        date: DateTime.now(),
      );
      await TransactionService.instance.updateTransaction(transaction);
      await added;
    });

    test('the percentage of the time goes from 0 to 100', () {
      expect(budget(from: 0, to: 0).todayPercent, inInclusiveRange(0, 100));
      expect(
        budget(from: 0, to: 0).todayPercent,
        closeTo((now.hour * 60 + now.minute) / 14.4, 0.5),
      );
    });

    test('recurrent rules are not listed in a budget', () async {
      await addTransaction(
        'rule',
        -30,
        account: 'bank',
        date: day(-20),
        repeatEach: Periodicity.month,
      );

      final listed = await TransactionService.instance
          .getTransactions(filters: budget().trFilters)
          .first;
      expect(listed, isEmpty);
    });
  });

  test('reaching exactly the target of a finished goal is a success', () {
    TargetProgressStatus? status(double percentage, bool isLimit) =>
        TargetProgressStatus.fromPercentages(
          percentage,
          120,
          budget().timelineStatus,
          isTargetLimit: isLimit,
        );

    expect(status(1, false), TargetProgressStatus.success);
    expect(status(0.99, false), TargetProgressStatus.fail);
    expect(status(1, true), TargetProgressStatus.success);
    expect(status(1.01, true), TargetProgressStatus.fail);
  });

  group('transfers in goals', () {
    setUp(() async {
      await addTransaction('in', 500, account: 'bank', to: 'savings');
      await addTransaction('out', 200, account: 'savings', to: 'bank');
    });

    test('the goal of an account follows its balance', () async {
      await addAccount('ves', currency: 'VES');
      await addTransaction(
        'exchange',
        40000,
        account: 'ves',
        to: 'savings',
        valueInDestiny: 100,
      );

      expect(await goal(accounts: ['savings']).currentValue.first, 500);
    });

    test('they do not count without accounts', () async {
      await addTransaction('i', 50, account: 'bank');
      await addTransaction('e', -20, account: 'bank');

      expect(await goal().currentValue.first, 150);
    });

    test('they do not count in the goals of some categories', () async {
      await addTransaction('i', 50, account: 'bank');
      await addTransaction('e', -20, account: 'bank');

      expect(
        await goal(
          accounts: ['bank'],
          categories: ['category'],
        ).currentValue.first,
        150,
      );
    });

    test('they are not an expense', () async {
      await addTransaction('e', -20, account: 'bank');

      expect(
        await goal(
          accounts: ['bank'],
          type: GoalType.expense,
        ).currentValue.first,
        120,
      );
    });
  });

  group('Hidden Mode', () {
    // The app always has a page that listens to it
    setUpAll(
      () => HiddenModeService.instance.visibleAccountIdsStream.listen((_) {}),
    );
    setUpAll(enableHiddenMode);
    tearDown(HiddenModeService.instance.lock);

    Future<List<double>> visibleValues() async {
      final targets = await watchVisibleTargets(
        Stream.value([
          goal(),
          goal(accounts: ['savings']),
          goal(accounts: ['bank', 'savings']),
          goal(accounts: ['bank']),
        ]),
      ).first;

      return [for (final target in targets) await target.currentValue.first];
    }

    test('hides the targets and the money of the savings', () async {
      await addTransaction('secret', 5000, account: 'savings');
      await addTransaction('visible', 10, account: 'bank');

      await HiddenModeService.instance.visibleAccountIdsStream.firstWhere(
        (ids) => ids.length == 1,
      );
      expect(await visibleValues(), [110, 110]);

      HiddenModeService.instance.unlockWithBiometric();
      await HiddenModeService.instance.visibleAccountIdsStream.firstWhere(
        (ids) => ids.length == 2,
      );
      expect(await visibleValues(), [5110, 5100, 5110, 110]);
    });

    test('the budgets do not count the hidden expenses', () async {
      await addTransaction('secret', -90, account: 'savings', date: day(-20));
      await addTransaction('visible', -10, account: 'bank', date: day(-20));

      final targets = await watchVisibleTargets(
        Stream.value([
          budget(),
          budget(accounts: ['savings']),
        ]),
      ).first;

      expect(await targets.single.currentValue.first, 10);
      // The accounts of the budget do not change if it is edited now
      expect(targets.single.trFilters.toDBModel().accountsIDs, isNull);
    });
  });
}
