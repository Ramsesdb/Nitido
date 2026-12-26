import 'package:flutter/material.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';
import 'package:nitido/core/models/mixins/financial_target_direction.enum.dart';
import 'package:nitido/core/models/mixins/financial_target_mixin.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';

class Goal extends GoalInDB
    with FinancialTargetMixin
    implements FinancialTarget {
  /// The icon that represent the tag entity
  static IconData get icon => Icons.flag_rounded;

  final TransactionFilterSetInDB _dbTrFilters;

  /// Accounts whose transactions do not count while the Hidden Mode is locked
  final Set<String> _hiddenAccountsIDs;

  Goal({
    required super.id,
    required super.name,
    required super.amount,
    required super.initialAmount,
    required super.startDate,
    super.endDate,
    required super.type,
    required TransactionFilterSetInDB trFilters,
    Set<String> hiddenAccountsIDs = const {},
  }) : _dbTrFilters = trFilters,
       _hiddenAccountsIDs = hiddenAccountsIDs,
       super(filterID: trFilters.id);

  @override
  Goal withoutAccounts(Set<String> accountsIDs) => Goal(
    id: id,
    name: name,
    amount: amount,
    initialAmount: initialAmount,
    startDate: startDate,
    endDate: endDate,
    type: type,
    trFilters: _dbTrFilters,
    hiddenAccountsIDs: accountsIDs,
  );

  @override
  double get targetAmount => amount;

  @override
  double get initialValue => initialAmount;

  @override
  bool get isTargetLimit => false;

  @override
  FinancialTargetDirection get targetDirection => type == GoalType.expense
      ? FinancialTargetDirection.toExpense
      : FinancialTargetDirection.toIncome;

  /// A savings goal about some accounts follows their balance, so the money
  /// that goes in or out with a transfer or an expense counts too.
  ///
  /// Without accounts a transfer does not save anything, and with categories
  /// the goal is about some incomes and not about the balance.
  List<TransactionType> get _transactionTypes => type == GoalType.expense
      ? [TransactionType.expense]
      : _dbTrFilters.accountsIDs != null && _dbTrFilters.categoriesIds == null
      ? TransactionType.values
      : [TransactionType.income];

  DateTime? get _rangeEnd => endDate == null ? null : endOfDay(endDate!);

  @override
  TransactionFilterSet get trFilters =>
      TransactionFilterSet.fromDB(_dbTrFilters).copyWith(
        status: TransactionStatus.getStatusThatCountsForStats(
          _dbTrFilters.status,
        ),
        isRecurrent: false,
        transactionTypes: _transactionTypes,
        excludeAccountsIDs: _hiddenAccountsIDs,
        minDate: startDate,
        maxDate: _rangeEnd,
      );

  @override
  get periodState =>
      DatePeriodState(datePeriod: DatePeriod.customRange(startDate, _rangeEnd));
}
