import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/date-utils/date_range_buckets.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';

void main() {
  List<PeriodBucket> split(DatePeriod period) {
    final state = DatePeriodState(datePeriod: period);
    final (start, end) = (state.startDate!, state.endDate!);
    final buckets = splitPeriod(state, start: start, end: end);

    // Whatever the period is, nothing is missing nor repeated
    expect(buckets.first.start, start);
    expect(buckets.last.end, end);
    for (var i = 1; i < buckets.length; i++) {
      expect(buckets[i].start, buckets[i - 1].end);
    }

    return buckets;
  }

  // As the date picker saves it
  DatePeriod range(DateTime first, DateTime last) => DatePeriod.customRange(
    first,
    DateTime(
      last.year,
      last.month,
      last.day + 1,
    ).subtract(const Duration(milliseconds: 1)),
  );

  test('the cycles have the bars of always', () {
    expect(split(const DatePeriod.withPeriods(Periodicity.day)), hasLength(1));
    expect(split(const DatePeriod.withPeriods(Periodicity.week)), hasLength(7));
    expect(
      split(
        const DatePeriod.withPeriods(Periodicity.month),
      ).map((e) => e.start.day),
      [1, 6, 10, 15, 20, 25],
    );
    expect(
      split(const DatePeriod.withPeriods(Periodicity.year)),
      hasLength(12),
    );
  });

  test('every custom range is covered', () {
    final first = DateTime(2025, 1, 20);

    for (var days = 0; days < 800; days++) {
      final buckets = split(range(first, DateTime(2025, 1, 20 + days)));

      expect(buckets.length, lessThanOrEqualTo(14), reason: '$days days');
    }
    for (var days = 1; days < 400; days++) {
      split(DatePeriod.lastDays(days));
    }
  });

  test('a range of two months has bars in both', () {
    expect(
      split(
        range(DateTime(2026, 3, 20), DateTime(2026, 4, 10)),
      ).map((e) => e.shortTitle),
      ['20-24', '25-31', '1-5', '6-9', '10'],
    );
  });

  test('the evolution always advances and finishes at the end', () {
    final start = DateTime(2026, 5, 10, 10);

    for (final end in [
      DateTime(2026, 5, 10, 10, 1),
      DateTime(2026, 5, 10, 23, 59, 59, 999),
      DateTime(2026, 6),
      DateTime(2036),
    ]) {
      final dates = evolutionDates(start, end);

      expect(dates.first, DateTime(2026, 5, 10));
      expect(dates.last, end);
      expect(dates.length, lessThanOrEqualTo(102));
    }
  });
}
