import 'dart:math';

import 'package:intl/intl.dart';
import 'package:nitido/core/extensions/date.extensions.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/date-utils/period_type.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';

/// A part of a period, without its [end], and its names in a chart.
typedef PeriodBucket = ({
  DateTime start,
  DateTime end,
  String shortTitle,
  String longTitle,
});

extension DatesOfBucket on PeriodBucket {
  bool contains(DateTime date) => !date.isBefore(start) && date.isBefore(end);
}

enum _BucketSize { day, monthPart, month, year }

/// Splits `[start, end)`, the dates of [period], into the bars of a chart.
///
/// The buckets are consecutive and do not go out of the range, so they always
/// add up to the total of the period.
List<PeriodBucket> splitPeriod(
  DatePeriodState period, {
  required DateTime start,
  required DateTime end,
}) {
  final days = (end.difference(start).inHours / 24).ceil();

  final size = switch (period.datePeriod.periodType) {
    PeriodType.cycle => switch (period.datePeriod.periodicity) {
      Periodicity.day || Periodicity.week => _BucketSize.day,
      Periodicity.month => _BucketSize.monthPart,
      Periodicity.year => _BucketSize.month,
    },
    PeriodType.allTime => _BucketSize.year,
    PeriodType.dateRange ||
    PeriodType.lastDays when days <= 7 => _BucketSize.day,
    PeriodType.dateRange ||
    PeriodType.lastDays when days <= 31 => _BucketSize.monthPart,
    PeriodType.dateRange ||
    PeriodType.lastDays when days <= 366 => _BucketSize.month,
    PeriodType.dateRange || PeriodType.lastDays => _BucketSize.year,
  };

  // Always from the calendar, since not every day has 24 hours
  DateTime next(DateTime date) => switch (size) {
    _BucketSize.day => DateTime(date.year, date.month, date.day + 1),
    _BucketSize.monthPart => DateTime(
      date.year,
      date.month + (date.day >= 25 ? 1 : 0),
      const [
        6,
        10,
        15,
        20,
        25,
      ].firstWhere((day) => day > date.day, orElse: () => 1),
    ),
    _BucketSize.month => DateTime(date.year, date.month + 1),
    _BucketSize.year => DateTime(date.year + 1),
  };

  (String, String) titles(DateTime start, DateTime end) {
    final lastDay = end.subtract(const Duration(milliseconds: 1));

    switch (size) {
      case _BucketSize.day:
        return (
          DateFormat.E().format(start),
          DateFormat.yMMMEd().format(start),
        );
      case _BucketSize.monthPart when start.day == lastDay.day:
        return ('${start.day}', DateFormat.MMMd().format(start));
      case _BucketSize.monthPart:
        final format = DateFormat.MMMd();
        return (
          '${start.day}-${lastDay.day}',
          '${format.format(start)} - ${format.format(lastDay)}',
        );
      case _BucketSize.month:
        return (
          DateFormat.MMM().format(start),
          DateFormat.yMMMM().format(start),
        );
      case _BucketSize.year:
        final year = DateFormat.y().format(start);
        return (year, year);
    }
  }

  final buckets = <PeriodBucket>[];

  for (var current = start; current.isBefore(end); current = next(current)) {
    final following = next(current);
    final bucketEnd = following.isAfter(end) ? end : following;
    final (shortTitle, longTitle) = titles(current, bucketEnd);

    buckets.add((
      start: current,
      end: bucketEnd,
      shortTitle: shortTitle,
      longTitle: longTitle,
    ));
  }

  return buckets;
}

/// Moments to draw in an evolution chart: the beginning of around 100 days at
/// most, and the [end] of the range.
List<DateTime> evolutionDates(DateTime start, DateTime end) {
  // At least one day, or the ranges under 24 hours would never advance
  final step = max(1, (end.difference(start).inDays / 100).ceil());

  return [
    for (
      var day = start.justDay();
      day.isBefore(end);
      day = day.justDay(dayOffset: step)
    )
      day,
    end,
  ];
}
