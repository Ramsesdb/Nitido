import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/transaction/balance_changes.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/budget/target_progress_status.enum.dart';
import 'package:nitido/core/models/budget/target_timeline_status.enum.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/models/mixins/financial_target_direction.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/utils/date_utils.dart';
import 'package:rxdart/rxdart.dart';

/// Interface for financial targets that can be displayed in the UI
abstract interface class FinancialTarget {
  String get id;
  String get name;
  TransactionFilterSet get trFilters;
  double get targetAmount;

  /// Amount the target starts with, before any transaction is counted
  double get initialValue;

  FinancialTargetDirection get targetDirection;
  DatePeriodState get periodState;

  /// Whether the target is a limit (e.g. Budget) or a goal to reach (e.g. Savings Goal)
  ///
  /// - True: Values above the target are BAD.
  /// - False: Values above the target are GOOD.
  bool get isTargetLimit;

  TargetTimelineStatus get timelineStatus;
  double? get todayPercent;
  Stream<TargetProgressStatus?> get progressStatus;
  Stream<double> get percentageAlreadyUsed;
  Stream<double> get currentValue;

  bool get isActive;
  bool get isPast;
  bool get isFuture;

  /// This target without the transactions of some accounts. Used by the Hidden
  /// Mode.
  FinancialTarget withoutAccounts(Set<String> accountsIDs);
}

/// Last moment of the day of [date]. The end date of a target is a day chosen
/// by the user, and what happens during it also counts.
DateTime endOfDay(DateTime date) => DateTime(
  date.year,
  date.month,
  date.day + 1,
).subtract(const Duration(milliseconds: 1));

/// Mixin for financial targets like Budgets and Goals
///
/// Goals can be of two types:
///  - Income/Savings → balance ≥ target
///  - Expense        → -balance ≥ target
///
/// Budgets are always of type Expense → -balance <= target
mixin FinancialTargetMixin implements FinancialTarget {
  @override
  double get initialValue => 0;

  /// Get the amount of money relative to this target for a given date, or for
  /// the current moment if it is null. What is out of the range of the target
  /// never counts.
  ///
  /// It can be listened to again, as the tabs do when they come back.
  Stream<double> getValueOnDate(DateTime? date) {
    var filters = trFilters;
    final end = filters.maxDate;

    if (date == null) {
      filters = filters.copyWith(untilNow: true);
    } else if (end == null || date.isBefore(end)) {
      filters = filters.copyWith(maxDate: date);
    }

    return Rx.defer(
      () => TransactionService.instance
          .getTransactionsValueBalance(filters: filters)
          .map(_valueFromBalance),
      reusable: true,
    );
  }

  /// Same as [getValueOnDate] for several [dates], that must be sorted, with a
  /// single query.
  Stream<List<double>> getValuesOnDates(List<DateTime> dates) =>
      Rx.combineLatest2(
        watchBalanceChanges(trFilters),
        ExchangeRateService.instance.watchRates(),
        (changes, rates) {
          final balance = <String, double>{};
          var next = 0;

          return dates.map((date) {
            while (next < changes.length && changes[next].date.isBefore(date)) {
              final change = changes[next++];
              balance.addAmount(change.currency, change.amount);
            }

            return _valueFromBalance(
              rates
                  .convertAll(
                    balance,
                    to:
                        appStateSettings[SettingKey.preferredCurrency] ??
                        ExchangeRateTable.baseCurrency,
                    source: appStateSettings[SettingKey.preferredRateSource],
                  )
                  .total,
            );
          }).toList();
        },
      );

  double _valueFromBalance(double balance) {
    final value =
        (targetDirection.isInverted ? -balance : balance) + initialValue;

    return value <= 0 ? 0 : value;
  }

  /// Get the amount of money relative to this target for the current date-time
  @override
  Stream<double> get currentValue {
    return getValueOnDate(null);
  }

  /// Get the percentage of the target already filled. The return value can be greater than 1 (>100%)
  @override
  Stream<double> get percentageAlreadyUsed {
    if (targetAmount == 0) return Stream.value(0.0);
    return currentValue.map((event) => event / targetAmount);
  }

  @override
  double? get todayPercent {
    final range = periodState.toDateTimeRange;
    if (range == null) return null;

    return getPercentBetweenDates(range, DateTime.now());
  }

  /// Get the current time status of the target based on the current date.
  @override
  TargetTimelineStatus get timelineStatus {
    final range = periodState.toDateTimeRange;
    if (range == null) return TargetTimelineStatus.active;

    final now = DateTime.now();
    if (now.compareTo(range.end) > 0) {
      return TargetTimelineStatus.past;
    }
    if (now.compareTo(range.start) < 0) {
      return TargetTimelineStatus.future;
    }
    return TargetTimelineStatus.active;
  }

  /// Whether or not the target is relative to the current datetime.
  /// That is, if the target has not already passed and has already started
  @override
  bool get isActive => timelineStatus == TargetTimelineStatus.active;

  /// True if the period range of the target has passed
  @override
  bool get isPast => timelineStatus == TargetTimelineStatus.past;

  /// True if the target has not started yet
  @override
  bool get isFuture => timelineStatus == TargetTimelineStatus.future;

  /// Get the process status of the budget based on the current date and value
  @override
  Stream<TargetProgressStatus?> get progressStatus {
    return percentageAlreadyUsed.map((percentage) {
      final tp = todayPercent != null ? todayPercent! / 100 : null;

      return TargetProgressStatus.fromPercentages(
        percentage,
        tp,
        timelineStatus,
        isTargetLimit: isTargetLimit,
      );
    });
  }
}
