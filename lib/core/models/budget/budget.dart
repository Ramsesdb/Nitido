import 'package:flutter/material.dart';
import 'package:nitido/core/database/app_db.dart'
    show BudgetInDB, TransactionFilterSetInDB;
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/mixins/financial_target_direction.enum.dart';
import 'package:nitido/core/models/mixins/financial_target_mixin.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/utils/date_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../transaction/transaction_type.enum.dart';
import 'target_timeline_status.enum.dart';

class Budget extends BudgetInDB
    with FinancialTargetMixin
    implements FinancialTarget {
  final TransactionFilterSetInDB _dbTrFilters;

  /// Accounts whose transactions do not count while the Hidden Mode is locked
  final Set<String> _hiddenAccountsIDs;

  @override
  bool get isTargetLimit => true;

  @override
  double get targetAmount => limitAmount;

  @override
  FinancialTargetDirection get targetDirection =>
      FinancialTargetDirection.toExpense;

  Budget({
    required super.id,
    required super.name,
    required super.limitAmount,
    required TransactionFilterSetInDB trFilters,
    super.intervalPeriod,
    super.startDate,
    super.endDate,
    Set<String> hiddenAccountsIDs = const {},
  }) : _dbTrFilters = trFilters,
       _hiddenAccountsIDs = hiddenAccountsIDs,
       super(filterID: trFilters.id);

  @override
  Budget withoutAccounts(Set<String> accountsIDs) => Budget(
    id: id,
    name: name,
    limitAmount: limitAmount,
    intervalPeriod: intervalPeriod,
    startDate: startDate,
    endDate: endDate,
    trFilters: _dbTrFilters,
    hiddenAccountsIDs: accountsIDs,
  );

  DateTimeRange get currentDateRange {
    final toReturn = periodState.getDates();

    // Since the budgets should define a periodicity or a mandatory custom range, the start and
    //  the end date will always be not null

    return DateTimeRange(start: toReturn.$1!, end: toReturn.$2!);
  }

  @override
  get periodState => DatePeriodState(
    datePeriod: intervalPeriod != null
        ? DatePeriod.withPeriods(intervalPeriod!)
        : DatePeriod.customRange(
            startDate,
            endDate == null ? null : endOfDay(endDate!),
          ),
  );

  @override
  double get todayPercent =>
      getPercentBetweenDates(currentDateRange, DateTime.now());

  /// Get the localized label of the timeline status. This is not the
  /// same as the enum display name. For example:
  ///
  /// - Enum display name: "Active"
  /// - Timeline status label: "Active budget"
  String timelineStatusLabel(BuildContext context) {
    final t = Translations.of(context).budgets.target_timeline_statuses;
    switch (timelineStatus) {
      case TargetTimelineStatus.active:
        return t.active;
      case TargetTimelineStatus.past:
        return t.past;
      case TargetTimelineStatus.future:
        return t.future;
    }
  }

  @override
  TransactionFilterSet get trFilters =>
      TransactionFilterSet.fromDB(_dbTrFilters).copyWith(
        status: TransactionStatus.getStatusThatCountsForStats(
          _dbTrFilters.status,
        ),
        isRecurrent: false,
        transactionTypes: [TransactionType.expense],
        excludeAccountsIDs: _hiddenAccountsIDs,
        minDate: currentDateRange.start,
        maxDate: currentDateRange.end,
      );
}
