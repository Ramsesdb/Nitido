import 'dart:math';

import 'package:flutter/material.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/extensions/date.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/models/tags/tag.dart';
import 'package:nitido/core/models/transaction/recurrency_data.dart';
import 'package:nitido/core/models/transaction/rule_recurrent_limit.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import 'next_pay_status.enum.dart';
import 'transaction_type.enum.dart';

class MoneyTransaction extends TransactionInDB {
  Category? category;
  Account account;
  Account? receivingAccount;
  RecurrencyData recurrentInfo;

  double? currentValueInPreferredCurrency;
  double? currentValueInDestinyInPreferredCurrency;

  List<Tag> tags;

  /// The [fixedValue] in the currency of the account, with the rate of today
  double? currentFixedValue;

  /// What was saved is only an estimate when there is a [fixedValue]
  @override
  double get value => currentFixedValue ?? super.value;

  MoneyTransaction({
    required super.id,
    required super.date,
    required super.value,
    required super.isHidden,
    required super.type,
    super.notes,
    super.title,
    super.status,
    super.valueInDestiny,
    super.locAddress,
    super.locLatitude,
    super.locLongitude,
    super.exchangeRateApplied,
    super.exchangeRateSource,
    super.exchangeRateCurrency,
    super.fixedValue,
    super.fixedCurrency,
    super.fixedRateSource,
    super.debtId,
    super.createdBy,
    super.modifiedBy,
    required super.createdAt,
    super.modifiedAt,
    required AccountInDB account,
    AccountInDB? receivingAccount,
    required CurrencyInDB accountCurrency,
    CurrencyInDB? receivingAccountCurrency,
    CategoryInDB? category,
    CategoryInDB? parentCategory,
    this.currentValueInDestinyInPreferredCurrency,
    this.currentValueInPreferredCurrency,
    required List<TagInDB> tags,
    super.endDate,
    super.intervalEach,
    super.intervalPeriod,
    super.remainingTransactions,
  }) : category = category != null
           ? Category.fromDB(category, parentCategory)
           : null,
       account = Account.fromDB(account, accountCurrency),
       receivingAccount =
           receivingAccount != null && receivingAccountCurrency != null
           ? Account.fromDB(receivingAccount, receivingAccountCurrency)
           : null,
       tags = tags.map((e) => Tag.fromTagInDB(e)).toList(),
       recurrentInfo = RecurrencyData(
         // "Every 0" could be saved before: its dates never moved forward, and
         // computing them until a day never ended
         intervalEach: intervalEach == null ? null : max(intervalEach, 1),
         intervalPeriod: intervalPeriod,
         ruleRecurrentLimit: intervalEach != null
             ? RecurrentRuleLimit(
                 endDate: endDate,
                 remainingIterations: remainingTransactions,
               )
             : null,
       ),
       super(
         accountID: account.id,
         categoryID: category?.id,
         receivingAccountID: receivingAccount?.id,
       );

  /// The [fixedValue] in the currency of the account with the rate of [date], or
  /// null if there is not one or its rate is unknown.
  double? fixedValueAt(ExchangeRateTable rates, {DateTime? date}) =>
      switch ((fixedValue, fixedCurrency)) {
        (final amount?, final currency?) => rates.convertFixed(
          amount,
          from: currency,
          to: account.currency,
          source: fixedRateSource,
          date: date,
        ),
        _ => null,
      };

  bool get isTransfer => type.isTransfer;
  bool get isIncomeOrExpense => type.isIncomeOrExpense;

  /// Display the title of the transaction, or the category in case the title is not specified for this transaction
  String displayName(BuildContext context) {
    final t = Translations.of(context);

    return title ??
        (isIncomeOrExpense
            ? category!.name
            : t.transfer.transfer_to(account: receivingAccount!.name));
  }

  /// Get the color that represent this category. Will be the category color when the transaction is an income or an expense, and the primary color of the app otherwise
  Color color(BuildContext context) => isIncomeOrExpense
      ? ColorHex.get(category!.color)
      : TransactionType.transfer.color(context);

  /// Get the balance (positive or negative) that this transaction cause to the user accounts.
  /// Returns null when the transaction cannot be converted to the preferred currency.
  double? getCurrentBalanceInPreferredCurrency() {
    if (currentValueInPreferredCurrency == null) return null;
    if (type == TransactionType.transfer) {
      final destiny =
          currentValueInDestinyInPreferredCurrency ??
          currentValueInPreferredCurrency!;
      return destiny - currentValueInPreferredCurrency!;
    }

    return currentValueInPreferredCurrency;
  }

  bool get isReversed {
    return type == TransactionType.expense && value > 0 ||
        type == TransactionType.income && value < 0;
  }

  static IconData get reversedIcon {
    return Icons.shuffle_on_rounded;
  }

  IconDisplayer getDisplayIcon(
    BuildContext context, {
    double size = 22,
    double? padding,
  }) => isIncomeOrExpense
      ? IconDisplayer.fromCategory(
          context,
          category: category!,
          size: size,
          padding: padding,
          borderRadius: 999999,
        )
      : IconDisplayer(
          mainColor: color(context),
          icon: TransactionType.transfer.icon,
          size: size,
          padding: padding,
          borderRadius: 999999,
        );

  NextPayStatus? get nextPayStatus {
    if (recurrentInfo.isNoRecurrent && status != TransactionStatus.pending) {
      return null;
    }

    return daysToPay() < 0
        ? NextPayStatus.delayed
        : daysToPay() <= 10
        ? NextPayStatus.comingSoon
        : NextPayStatus.planified;
  }

  /// Get the days to the next payment. Will return an error in case of a non-recurrent transactions that is not pending
  ///
  /// If the day has already passed, it will return a negative number. They are
  /// days of the calendar: what is for tomorrow is one day away at any hour.
  int daysToPay() {
    if (recurrentInfo.isNoRecurrent && status != TransactionStatus.pending) {
      throw Exception(
        'The transaction should be recurrent or pending to get this data',
      );
    }

    return date.toLocal().dayDifference(DateTime.now());
  }

  /// Get the money that this transaction would generate for a given periodicity, without taken into account the start and end dates of a recurrency.
  /// It is in the currency of the account.
  double getUnifiedMoneyForAPeriod({required Periodicity periodicity}) =>
      _unifyForAPeriod(value, periodicity);

  /// Same as [getUnifiedMoneyForAPeriod], but how much it changes the balance of
  /// the user, in the preferred currency. It is null without an exchange rate.
  double? getUnifiedBalanceForAPeriod({required Periodicity periodicity}) {
    if (isTransfer) return 0;

    final balance = getCurrentBalanceInPreferredCurrency();

    return balance == null ? null : _unifyForAPeriod(balance, periodicity);
  }

  double _unifyForAPeriod(double baseValue, Periodicity periodicity) {
    if (recurrentInfo.isNoRecurrent) {
      return baseValue;
    }

    final intervalEachDivider = recurrentInfo.intervalEach ?? 1;

    baseValue = baseValue / intervalEachDivider;

    if (recurrentInfo.intervalPeriod != null) {
      return baseValue *
          Periodicity.getConversionFactor(
            recurrentInfo.intervalPeriod!,
            periodicity,
          );
    }

    throw Exception('We could not calculate this value');
  }

  bool get isOnLastPayment => getNextDatesOfRecurrency(limit: 2).length == 1;

  DateTime? get followingDateToNext =>
      getNextDatesOfRecurrency(limit: 2).elementAtOrNull(1);

  /// Get the following dates of a recurring transaction
  ///
  /// You can pass certain limits (date or number of iter.) as parameters so that the function does not return an array of infinite dates. These limits will not be taken into account if there is already a stricter limit in the transaction.
  List<DateTime> getNextDatesOfRecurrency({DateTime? untilDate, int? limit}) {
    if (recurrentInfo.isNoRecurrent) {
      throw Exception(
        'The transaction should be recurrent to get the following dates',
      );
    }

    List<DateTime> toReturn = [];

    final trRemainingIter =
        recurrentInfo.ruleRecurrentLimit?.remainingIterations;
    if (trRemainingIter != null && (limit == null || trRemainingIter < limit)) {
      limit = trRemainingIter;
    }

    final trEndDate = recurrentInfo.ruleRecurrentLimit?.endDate;

    if (trEndDate != null &&
        (untilDate == null || trEndDate.compareTo(untilDate) < 0)) {
      untilDate = trEndDate;
    }

    if (untilDate == null && limit == null) {
      throw Exception('Trying to calculate infinite dates');
    }

    if (limit == 0) {
      return toReturn;
    }

    toReturn.add(date);

    while (limit == null || toReturn.length < limit) {
      final next = _getDateAfter(toReturn.length);

      if (untilDate != null && next.compareTo(untilDate) > 0) {
        break;
      }

      toReturn.add(next);
    }

    return toReturn;
  }

  /// Date of the payment that comes [payments] times after the current one
  DateTime _getDateAfter(int payments) {
    final intervals = recurrentInfo.intervalEach! * payments;

    final months = switch (recurrentInfo.intervalPeriod!) {
      Periodicity.day => null,
      Periodicity.week => null,
      Periodicity.month => intervals,
      Periodicity.year => intervals * DateTime.monthsPerYear,
    };

    if (months == null) {
      final isWeekly = recurrentInfo.intervalPeriod == Periodicity.week;

      return date.copyWith(
        day: date.day + intervals * (isWeekly ? DateTime.daysPerWeek : 1),
      );
    }

    final month = date.month + months;

    // A payment of the 31st is the last day in the months without that day
    final lastDayOfMonth = DateTime(date.year, month + 1, 0).day;

    return date.copyWith(month: month, day: min(date.day, lastDayOfMonth));
  }
}
