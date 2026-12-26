import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/extensions/date.extensions.dart';
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/period_type.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/utils/constants.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

part 'date_period_state.g.dart';

/// See [DatePeriodState.getComparisonDates].
typedef ComparisonDates = ({
  DateTime start,
  DateTime end,
  DateTime previousStart,
  DateTime previousEnd,
});

@CopyWith()
class DatePeriodState {
  final DatePeriod datePeriod;
  final int periodModifier;

  const DatePeriodState({
    this.datePeriod = const DatePeriod(periodType: PeriodType.cycle),
    this.periodModifier = 0,
  });

  DateTime? get startDate => getDates().$1;
  DateTime? get endDate => getDates().$2;

  /// End date to show to the user. Weekly and "last N days" periods end at the
  /// (exclusive) midnight of the next day, so their last day is the one before.
  DateTime? get displayEndDate {
    final end = endDate;
    final isWeek =
        datePeriod.periodType == PeriodType.cycle &&
        datePeriod.periodicity == Periodicity.week;

    if (end == null ||
        !(isWeek || datePeriod.periodType == PeriodType.lastDays)) {
      return end;
    }

    return DateTime(end.year, end.month, end.day - 1);
  }

  @override
  String toString() {
    return 'DatePeriodState(datePeriod: $datePeriod, modifier $periodModifier) -> [$startDate, $endDate]';
  }

  /// Indicates whether the normal app behavior allows the user to navigate to the previous or previous period
  bool get canNavigate => datePeriod.periodType == PeriodType.cycle;

  DateTimeRange? get toDateTimeRange {
    if (startDate == null || endDate == null) {
      return null;
    }

    return DateTimeRange(start: startDate!, end: endDate!);
  }

  /// Given the current period status, return the dates of the next period
  (DateTime? fromDate, DateTime? toDate) getNextDates() {
    return getDates(periodModifier: periodModifier + 1);
  }

  /// Given the current period status, return the dates of the next period
  (DateTime? fromDate, DateTime? toDate) getPrevDates() {
    return getDates(periodModifier: periodModifier - 1);
  }

  /// The days of the period that have passed, and as many days at the start of
  /// the previous one, to compare what was spent or earned in both. A period that
  /// is over is compared with the whole previous one.
  ///
  /// It is null when there is nothing to compare with, like with the whole
  /// history or with a period that has not started.
  ComparisonDates? getComparisonDates() {
    final (start, end) = getDates();
    final (previousStart, previousEnd) = getPrevDates();

    if (start == null ||
        end == null ||
        previousStart == null ||
        previousEnd == null) {
      return null;
    }

    final tomorrow = DateTime(currentYear, currentMonth, currentDayOfMonth + 1);

    if (!end.isAfter(tomorrow)) {
      return (
        start: start,
        end: end,
        previousStart: previousStart,
        previousEnd: previousEnd,
      );
    }

    if (!start.isBefore(tomorrow)) return null;

    // By calendar days, and the previous period can be shorter
    final sameDays = previousStart.copyWith(
      day: previousStart.day + tomorrow.dayDifference(start),
    );

    return (
      start: start,
      end: tomorrow,
      previousStart: previousStart,
      previousEnd: sameDays.isBefore(previousEnd) ? sameDays : previousEnd,
    );
  }

  /// Get the dates of the current period status
  (DateTime? fromDate, DateTime? toDate) getDates({int? periodModifier}) {
    periodModifier ??= this.periodModifier;

    switch (datePeriod.periodType) {
      case PeriodType.cycle:
        final (
          DateTime fromDate,
          DateTime toDate,
        ) = switch (datePeriod.periodicity) {
          Periodicity.year => (
            DateTime(currentYear + periodModifier, 1, 1),
            DateTime(currentYear + 1 + periodModifier, 1, 1),
          ),
          Periodicity.month => (
            DateTime(currentYear, currentMonth + periodModifier, 1),
            DateTime(currentYear, currentMonth + 1 + periodModifier, 1),
          ),
          // From Monday at midnight to the next Monday at midnight
          Periodicity.week => (
            DateTime(
              currentYear,
              currentMonth,
              currentDayOfMonth - currentWeekday + 1 + 7 * periodModifier,
            ),
            DateTime(
              currentYear,
              currentMonth,
              currentDayOfMonth - currentWeekday + 8 + 7 * periodModifier,
            ),
          ),
          Periodicity.day => (
            DateTime(
              currentYear,
              currentMonth,
              currentDayOfMonth + periodModifier,
            ),
            DateTime(
              currentYear,
              currentMonth,
              currentDayOfMonth + 1 + periodModifier,
            ),
          ),
        };

        return (fromDate, toDate);

      case PeriodType.dateRange:
        final dateRange = datePeriod.customDateRange;
        final startOrEndIsNull = dateRange.$1 == null || dateRange.$2 == null;

        if (periodModifier != 0 && startOrEndIsNull) {
          return (null, null);
        } else if (startOrEndIsNull) {
          return (dateRange.$1, dateRange.$2);
        }

        // Both days of the range count: from the 1st to the 10th there are ten
        final days = dateRange.$2!.dayDifference(dateRange.$1!) + 1;

        // By calendar days, since not every day has 24 hours
        DateTime move(DateTime date) =>
            date.copyWith(day: date.day + days * periodModifier!);

        return (move(dateRange.$1!), move(dateRange.$2!));

      case PeriodType.lastDays:
        // The end bound is exclusive and must be the start of the next day,
        // not the current instant. Otherwise the ranges are frozen at build
        // time and a transaction created right after is left out until the
        // widget rebuilds.
        final currentEndDate = DateTime(
          currentYear,
          currentMonth,
          currentDayOfMonth + 1 + periodModifier * datePeriod.lastDays,
        );

        return (
          currentEndDate.subtract(Duration(days: datePeriod.lastDays)),
          currentEndDate,
        );

      case PeriodType.allTime:
        return (null, null);
    }
  }

  String getText(BuildContext context, {bool showLongMonth = true}) {
    final t = Translations.of(context);

    String defaultFormatting() {
      final withoutYearDateFormat = showLongMonth
          ? DateFormat.MMMMd()
          : DateFormat.MMMd();
      final withYearDateFormat = showLongMonth
          ? DateFormat.yMMMd()
          : DateFormat.yMd();

      final startDateStr = startDate == null
          ? '---'
          : (startDate!.year == currentYear
                    ? withoutYearDateFormat
                    : withYearDateFormat)
                .format(startDate!);

      final lastDate = displayEndDate;
      final endDateStr = lastDate == null
          ? '---'
          : (lastDate.year == currentYear
                    ? withoutYearDateFormat
                    : withYearDateFormat)
                .format(lastDate);

      return '$startDateStr - $endDateStr';
    }

    switch (datePeriod.periodType) {
      case PeriodType.cycle:
        if (datePeriod.periodicity == Periodicity.year) {
          return DateFormat.y().format(startDate!);
        }

        if (datePeriod.periodicity == Periodicity.month) {
          if (startDate!.year == currentYear) {
            return DateFormat.MMMM().format(startDate!);
          }

          if (showLongMonth) {
            return DateFormat.yMMMM().format(startDate!);
          }

          return DateFormat.yMMM().format(startDate!);
        }

        return defaultFormatting();

      case PeriodType.lastDays:
        if (periodModifier == 0) {
          return t.general.time.ranges.types.last_days_form(
            x: datePeriod.lastDays,
          );
        }

        return defaultFormatting();

      case PeriodType.dateRange:
        if (datePeriod.customDateRange.$1 == null &&
            datePeriod.customDateRange.$2 == null) {
          return PeriodType.allTime.titleText(context);
        }

        return defaultFormatting();

      case PeriodType.allTime:
        return datePeriod.periodType.titleText(context);
    }
  }
}
