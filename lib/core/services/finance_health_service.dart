import 'dart:math';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart' show OrderBy, OrderingTerm;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/transaction/balance_changes.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';

import '../models/transaction/transaction_type.enum.dart';

class FinanceHealthAttrScore {
  /// A number between 0 and 100
  final double? score;

  /// The weight of this stat in the financial health
  final int weight;

  const FinanceHealthAttrScore({required this.score, required this.weight});

  bool get canNotBeCalculated => score == null;

  double? get weightedValue {
    if (score == null) return null;

    return weight * score! / 100;
  }

  String weightedValueString({int decimalPlaces = 0}) {
    final toConvert = weightedValue;

    if (toConvert == null) return 'NA';

    return toConvert.toStringAsFixed(decimalPlaces);
  }

  String getScoreReviewTitle(
    BuildContext context, {
    GenderContext genderContext = GenderContext.male,
  }) => FinanceHealthData.getHealthyValueReviewTitle(
    context,
    value: score,
    genderContext: genderContext,
  );
}

class FinanceHealthData {
  /// Number of months you could survive without any income
  final double? monthsWithoutIncome;

  /// Percentage of income that is not spent, or null when there is not enough
  /// data to know it
  final double? savingsPercentage;

  const FinanceHealthData({
    required this.monthsWithoutIncome,
    required this.savingsPercentage,
  });

  /// Wheter or not the healthy score is calculable (i.e. has a value)
  bool get healthyScoreCalculable => healthyScore != null;

  double? get healthyScore {
    if ([
      savingPercentageScore,
      monthsWithoutIncomeScore,
    ].any((element) => element.canNotBeCalculated)) {
      return null;
    }

    final score =
        savingPercentageScore.weightedValue! +
        monthsWithoutIncomeScore.weightedValue!;

    return clampDouble(score, 0, 100);
  }

  String healthyScoreString({int decimalPlaces = 0}) {
    final toConvert = healthyScore;

    if (toConvert == null) return 'NA';

    return toConvert.toStringAsFixed(decimalPlaces);
  }

  FinanceHealthAttrScore get monthsWithoutIncomeScore {
    return FinanceHealthAttrScore(
      score: monthsWithoutIncome == null
          ? null
          : min(monthsWithoutIncome! * 10, 100),
      weight: monthsWithoutIncomeWeight,
    );
  }

  FinanceHealthAttrScore get savingPercentageScore {
    final savingsPercentage = this.savingsPercentage;

    if (savingsPercentage == null) {
      return FinanceHealthAttrScore(
        score: null,
        weight: savingPercentageWeight,
      );
    }

    final double toReturn;

    if (savingsPercentage <= 10.109) {
      // To desmos: \frac{100}{1+e^{-5-0.95\left(x-\ 15\right)}}-2
      toReturn = 100 / (1 + exp(-5 - 0.95 * (savingsPercentage - 15))) - 2;
    } else {
      // To desmos: \frac{100}{1+e^{-1.25+-0.2\left(x-\ 15\right)}}
      toReturn = 100 / (1 + exp(-1.25 - 0.2 * (savingsPercentage - 15))) - 2;
    }

    return FinanceHealthAttrScore(
      score: clampDouble(toReturn, 0, 100),
      weight: savingPercentageWeight,
    );
  }

  final int savingPercentageWeight = 50;
  final int monthsWithoutIncomeWeight = 50;

  /// From red to green, readable on the cards: lighter in the dark themes, where
  /// a deep red can not be read, and darker in the light ones when the yellows
  /// and greens would be too pale.
  static Color getHealthyValueColor(
    double? healthyValue, {
    required bool isDark,
  }) {
    if (healthyValue == null) {
      return isDark ? Colors.grey : Colors.grey.shade700;
    }

    var color = HSLColor.fromAHSL(
      1,
      clampDouble(healthyValue, 0, 100),
      1,
      isDark ? 0.65 : 0.35,
    );
    while (!isDark && color.toColor().computeLuminance() > 0.15) {
      color = color.withLightness(color.lightness - 0.01);
    }

    return color.toColor();
  }

  String getHealthyScoreReviewDescr(BuildContext context) {
    final t = Translations.of(context);

    if (healthyScore == null) {
      return t.financial_health.review.descr.insufficient_data;
    } else if (healthyScore! < 20) {
      return t.financial_health.review.descr.very_bad;
    } else if (healthyScore! < 40) {
      return t.financial_health.review.descr.bad;
    } else if (healthyScore! < 60) {
      return t.financial_health.review.descr.normal;
    } else if (healthyScore! < 80) {
      return t.financial_health.review.descr.good;
    } else {
      return t.financial_health.review.descr.very_good;
    }
  }

  String getHealthyScoreReviewTitle(BuildContext context) =>
      getHealthyValueReviewTitle(
        context,
        value: healthyScore,
        genderContext: GenderContext.female,
      );

  static String getHealthyValueReviewTitle(
    BuildContext context, {
    required double? value,
    GenderContext genderContext = GenderContext.male,
  }) {
    final t = Translations.of(context);

    if (value == null) {
      return t.financial_health.review.insufficient_data(
        context: genderContext,
      );
    } else if (value < 20) {
      return t.financial_health.review.very_bad(context: genderContext);
    } else if (value < 40) {
      return t.financial_health.review.bad(context: genderContext);
    } else if (value < 60) {
      return t.financial_health.review.normal(context: genderContext);
    } else if (value < 80) {
      return t.financial_health.review.good(context: genderContext);
    } else {
      return t.financial_health.review.very_good(context: genderContext);
    }
  }

  String getMonthsWithoutIncomeResume(BuildContext context) {
    final t = Translations.of(context);

    if (monthsWithoutIncome == null) {
      return t.financial_health.months_without_income.insufficient_data;
    }

    if (monthsWithoutIncome == 0) {
      return t.financial_health.months_without_income.text_zero;
    }

    if (monthsWithoutIncome == 1) {
      return t.financial_health.months_without_income.text_one;
    }

    if (monthsWithoutIncome! > 999) {
      return t.financial_health.months_without_income.text_infinite;
    }

    return t.financial_health.months_without_income.text_other(
      n: monthsWithoutIncome!.toStringAsFixed(0),
    );
  }
}

class FinanceHealthService {
  /// Returns the number of months that the user can live without income, taking
  /// into account their spending rate in the period of the [filters].
  ///
  /// The rate only looks at the days that have already happened since the user
  /// has data. It uses the last 30 days when the period has less, so that it
  /// makes sense at the beginning of a month.
  Stream<double?> getMonthsWithoutIncome({
    required TransactionFilterSet filters,
  }) {
    final now = DateTime.now();
    final isPast = filters.maxDate?.isBefore(now) ?? false;
    final end = isPast ? filters.maxDate! : now;

    // Without a fixed date, to also get the transactions added later
    final untilEnd = filters.onlyCounted.copyWith(
      minDate: null,
      maxDate: isPast ? end : null,
      untilNow: !isPast,
    );

    return _getFirstDate(filters).switchMap((firstDate) {
      final lastMonth = DateTime(end.year, end.month, end.day - 30);

      var start = filters.minDate ?? firstDate ?? lastMonth;
      if (start.isAfter(lastMonth)) start = lastMonth;
      if (firstDate != null && start.isBefore(firstDate)) start = firstDate;

      final days = max(end.difference(start).inHours / 24, 1.0);

      final inPeriod = untilEnd.copyWith(minDate: start);

      return Rx.combineLatest3(
        TransactionService.instance.countTransactions(filters: inPeriod),
        AccountService.instance.getAccountsMoney(
          accountIds: filters.accountsIDs,
          trFilters: untilEnd,
          date: isPast ? end : null,
        ),
        TransactionService.instance.getTransactionsValueBalance(
          filters: inPeriod.copyWith(
            transactionTypes: [TransactionType.expense],
          ),
          // The same exchange rates as the ones of the balance above
          exchDate: isPast ? end : null,
        ),
        (numberOfTransactions, accountsMoney, expense) {
          if (numberOfTransactions < 4 || expense >= 0) return null;

          final monthlyExpense = -expense / days * 30;

          return max(accountsMoney / monthlyExpense, 0.0);
        },
      );
    });
  }

  /// When the data of the user starts: the opening of the first account or the
  /// first transaction, whatever is older.
  Stream<DateTime?> _getFirstDate(TransactionFilterSet filters) =>
      Rx.combineLatest2(
        filters.accounts(),
        TransactionService.instance.getTransactions(
          filters: filters.onlyCounted.copyWith(minDate: null, maxDate: null),
          orderBy: (t, _, _, _, _, _, _) => OrderBy([OrderingTerm.asc(t.date)]),
          limit: 1,
        ),
        (accounts, transactions) => [
          ...accounts.map((e) => e.date),
          ...transactions.map((e) => e.date),
        ].minOrNull,
      ).distinct();

  /// Returns a number (from 0 to 100) with the user's savings percentage for a
  /// given period (if specified).
  ///
  /// It is null without any income and with just a few transactions: maybe the
  /// user has not been paid yet.
  Stream<double?> getSavingPercentage({required TransactionFilterSet filters}) {
    return Rx.combineLatest3(
      TransactionService.instance.countTransactions(
        filters: filters.onlyCounted,
      ),
      TransactionService.instance.getTransactionsValueBalance(
        filters: filters.copyWith(transactionTypes: [TransactionType.income]),
      ),
      TransactionService.instance.getTransactionsValueBalance(
        filters: filters.copyWith(transactionTypes: [TransactionType.expense]),
      ),
      (numberOfTransactions, income, expense) {
        if (income <= 0) return numberOfTransactions < 10 ? null : 0;

        return clampDouble((income + expense) / income * 100, 0, 100);
      },
    );
  }

  /// Return a decimal number between 0 and 100 with the healthy value
  Stream<FinanceHealthData> getHealthyValue({
    required TransactionFilterSet filters,
  }) {
    return Rx.combineLatest2(
      getMonthsWithoutIncome(filters: filters),
      getSavingPercentage(filters: filters),
      (res0, res1) =>
          FinanceHealthData(monthsWithoutIncome: res0, savingsPercentage: res1),
    );
  }
}
