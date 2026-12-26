import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/date-utils/period_type.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  DateTime daysAgo(int days) =>
      DateTime(today.year, today.month, today.day - days);

  test('a month still running compares the days that have passed', () {
    final dates = const DatePeriodState().getComparisonDates()!;
    final previousMonth = DateTime(now.year, now.month - 1);
    final sameDay = DateTime(now.year, now.month - 1, now.day + 1);
    final month = DateTime(now.year, now.month);

    expect(dates.start, month);
    expect(dates.end, DateTime(now.year, now.month, now.day + 1));
    expect(dates.previousStart, previousMonth);
    // The previous month can be shorter
    expect(dates.previousEnd, sameDay.isBefore(month) ? sameDay : month);
  });

  test('the last days compare with the days before them', () {
    const period = DatePeriodState(datePeriod: DatePeriod.lastDays(7));
    final dates = period.getComparisonDates()!;

    expect(dates.start, daysAgo(6));
    expect(dates.previousStart, daysAgo(13));
    expect(dates.previousEnd, dates.start);
  });

  test('a range that is over compares with the whole range before it', () {
    final period = DatePeriodState(
      datePeriod: DatePeriod.customRange(daysAgo(20), daysAgo(10)),
    );
    final dates = period.getComparisonDates()!;

    expect(dates.start, daysAgo(20));
    expect(dates.end, daysAgo(10));
    expect(dates.previousStart, daysAgo(31));
    expect(dates.previousEnd, daysAgo(21));
  });

  test('there is nothing to compare the whole history with', () {
    const period = DatePeriodState(datePeriod: DatePeriod.allTime());

    expect(period.getComparisonDates(), isNull);
  });

  test('a period that has not started is not compared', () {
    final period = DatePeriodState(
      datePeriod: DatePeriod.customRange(daysAgo(-5), daysAgo(-10)),
    );

    expect(period.getComparisonDates(), isNull);
  });

  test('a saved period is read back', () {
    for (final period in [
      const DatePeriod(periodType: PeriodType.cycle),
      const DatePeriod.withPeriods(Periodicity.week),
      const DatePeriod.lastDays(180),
      const DatePeriod.allTime(),
      DatePeriod.customRange(DateTime(2025, 3), DateTime(2025, 4, 1, 23, 59)),
      const DatePeriod.customRange(null, null),
    ]) {
      final read = DatePeriod.tryFromJson(period.toJson())!;

      expect(read.periodType, period.periodType);
      expect(read.periodicity, period.periodicity);
      expect(read.lastDays, period.lastDays);
      expect(read.customDateRange, period.customDateRange);
    }
  });

  test('a period that can not be read is ignored', () {
    for (final json in [
      null,
      '',
      '[]',
      '{"type": "fortnight"}',
      '{"type": "cycle", "periodicity": "month", "lastDays": "7"}',
    ]) {
      expect(DatePeriod.tryFromJson(json), isNull, reason: '$json');
    }
  });
}
