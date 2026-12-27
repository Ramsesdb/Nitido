import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/home/dashboard_widgets/widgets/total_balance_summary_widget.dart';
import 'package:nitido/app/home/widgets/converted_amount.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/date-utils/period_type.dart';
import 'package:nitido/core/presentation/widgets/trending_value.dart';

import '../../support/app_database.dart';
import '../../support/hidden_mode.dart';
import '../../support/widgets.dart';

/// The month of a clock that the test can move.
class _MonthOfClock extends DatePeriodState {
  const _MonthOfClock();

  static DateTime now = DateTime(2025, 12, 31);

  @override
  (DateTime?, DateTime?) getDates({int? periodModifier}) =>
      (DateTime(now.year, now.month), DateTime(now.year, now.month + 1));
}

Widget _total({
  DatePeriodState period = const DatePeriodState(),
  String source = 'bcv',
}) => wrapWithApp(
  SingleChildScrollView(
    child: TotalBalanceSummaryWidget(
      dateRangeService: period,
      rateSource: source,
      onRateSourceChanged: (_) {},
    ),
  ),
);

/// The warnings about money that is not in a total
List<String> _hints(WidgetTester tester) => tester
    .widgetList<Tooltip>(
      find.descendant(
        of: find.byType(MissingRateHint),
        matching: find.byType(Tooltip),
      ),
    )
    .map((tooltip) => tooltip.message!)
    .toList();

void main() {
  useAppDatabaseInWidgets();

  group('100 USD and 48,500 Bs, at 485 Bs (BCV) and 970 Bs (parallel)', () {
    for (final (mode, preferred, secondary, source, expected) in [
      ('dual', 'USD', 'VES', 'bcv', [r'$200.00', 'Bs.S97,000.00']),
      ('dual', 'USD', 'VES', 'paralelo', [r'$150.00', 'Bs.S145,500.00']),
      ('dual', 'VES', 'USD', 'bcv', ['Bs.S97,000.00', r'$200.00']),
      ('single_usd', 'USD', null, 'bcv', [r'$200.00']),
      ('single_bs', 'VES', null, 'bcv', ['Bs.S97,000.00']),
      ('single_other', 'EUR', null, 'bcv', ['€100.00']),
      // The preferred currency does not match the mode
      ('single_usd', 'EUR', null, 'bcv', [r'$200.00']),
      ('single_usd', 'VES', null, 'bcv', [r'$200.00']),
    ]) {
      testWidgets('$mode $preferred/$secondary with $source', (tester) async {
        await tester.runAsync(() async {
          await addAccount('usd', iniValue: 100);
          await addAccount('ves', currency: 'VES', iniValue: 48500);
          await addRate(485);
          await addRate(970, source: 'paralelo');
          await addRate(0.5, currency: 'EUR', source: 'auto_frankfurter');
          await setCurrencyMode(mode, preferred, secondary);
        });
        await tester.pumpWidget(_total(source: source));
        await settle(tester);

        // The total and its equivalence, not the change of the period
        final amounts = textOf(
          tester,
          find.byType(ConvertedAmountText),
        ).split('|').where((text) => text.contains(RegExp('[€S\$]\\d')));
        final hints = _hints(tester);
        await unmount(tester);

        expect(amounts, expected);
        expect(hints, isEmpty);
      });
    }
  });

  testWidgets('follows the change of mode, without the rates changing', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('usd', iniValue: 100);
      await addRate(485);
    });
    await tester.pumpWidget(_total());
    await settle(tester);
    final before = textOf(tester);

    await tester.runAsync(() => setCurrencyMode('single_bs', 'VES'));
    await settle(tester);
    final after = textOf(tester);
    await unmount(tester);

    expect(before, contains(r'$100'));
    expect(after, contains('Bs.S48,500'));
    expect(after, isNot(contains(r'$')));
  });

  testWidgets('warns when some money is not in the total', (tester) async {
    await tester.runAsync(() async {
      await addAccount('usd', iniValue: 100);
      await addAccount('ves', currency: 'VES', iniValue: 48500);
      // Nothing is missing if there is no money
      await addAccount('eur', currency: 'EUR');
    });
    await tester.pumpWidget(_total());
    await settle(tester);
    final hints = _hints(tester);
    await unmount(tester);

    // One in each line: the first total does not have the bolivars, and the
    // second one the dollars
    expect(hints, [contains('VES'), contains('USD')]);
    expect(hints.join(), isNot(contains('EUR')));
  });

  testWidgets('does not count the hidden accounts', (tester) async {
    final hiddenMode = HiddenModeService.instance;
    await tester.runAsync(() async {
      await addAccount('normal', iniValue: 100);
      await addAccount('saving', iniValue: 900, type: AccountType.saving);
      await enableHiddenMode();
    });
    addTearDown(hiddenMode.unlockWithBiometric);

    await tester.pumpWidget(_total());
    await settle(tester);
    final locked = textOf(tester);

    hiddenMode.unlockWithBiometric();
    await settle(tester);
    final unlocked = textOf(tester);
    await unmount(tester);

    expect(locked, contains(r'$100'));
    expect(unlocked, contains(r'$1,000'));
  });

  testWidgets('compares with the new month when the month changes', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('usd', iniValue: 100, date: DateTime(2025));
      await addTransaction(
        'december',
        100,
        account: 'usd',
        date: DateTime(2025, 12, 10),
      );
      await addTransaction(
        'january',
        -50,
        account: 'usd',
        date: DateTime(2026, 1, 2),
      );
    });
    double variation() =>
        tester.widget<TrendingValue>(find.byType(TrendingValue)).percentage!;

    _MonthOfClock.now = DateTime(2025, 12, 31);
    await tester.pumpWidget(_total(period: const _MonthOfClock()));
    await settle(tester);
    final december = variation();

    _MonthOfClock.now = DateTime(2026, 1, 3);
    await tester.pumpWidget(_total(period: const _MonthOfClock()));
    await settle(tester);
    final january = variation();
    await unmount(tester);

    expect(december, isPositive);
    expect(january, isNegative);
  });

  testWidgets('does not compare a month with a corrected balance in it', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('usd', iniValue: 100, date: DateTime(2025));
      await BalanceCorrectionService.instance.add(
        'usd',
        500,
        date: DateTime(2025, 12, 20),
      );
      await addTransaction(
        'january',
        -50,
        account: 'usd',
        date: DateTime(2026, 1, 2),
      );
    });

    _MonthOfClock.now = DateTime(2025, 12, 31);
    await tester.pumpWidget(_total(period: const _MonthOfClock()));
    await settle(tester);
    final december = find.byType(TrendingValue).evaluate().length;

    _MonthOfClock.now = DateTime(2026, 1, 3);
    await tester.pumpWidget(_total(period: const _MonthOfClock()));
    await settle(tester);
    final january = tester
        .widget<TrendingValue>(find.byType(TrendingValue))
        .percentage!;
    await unmount(tester);

    expect(december, 0);
    expect(january, closeTo(-0.1, 1e-9));
  });

  testWidgets('does not leave queries behind', (tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 8; i++) {
        await addAccount('$i', currency: i.isEven ? 'USD' : 'VES', iniValue: 1);
      }
      await addRate(485);
    });
    await settle(tester);
    final initial = countLiveQueries();

    await tester.pumpWidget(_total());
    await settle(tester);
    final before = countLiveQueries();

    for (var i = 1; i <= 6; i++) {
      await tester.pumpWidget(
        _total(
          source: i.isEven ? 'bcv' : 'paralelo',
          period: DatePeriodState(
            datePeriod: DatePeriod(
              periodType: PeriodType.lastDays,
              lastDays: 5 + i,
            ),
          ),
        ),
      );
      await settle(tester, 4);
    }
    final after = countLiveQueries();
    await unmount(tester);

    expect(after, lessThanOrEqualTo(before));
    expect(countLiveQueries(), lessThanOrEqualTo(initial));
  });
}
