import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/models/date-utils/date_period.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';

void main() {
  /// The range that the period picker builds: from the midnight of [first] to
  /// the last millisecond of [last].
  DatePeriodState range(DateTime first, DateTime last) => DatePeriodState(
    datePeriod: DatePeriod.customRange(
      first,
      DateTime(
        last.year,
        last.month,
        last.day + 1,
      ).subtract(const Duration(milliseconds: 1)),
    ),
  );

  DateTime endOfDay(int year, int month, int day) =>
      DateTime(year, month, day + 1).subtract(const Duration(milliseconds: 1));

  group('DatePeriodState custom range', () {
    // Ten days
    final period = range(DateTime(2025, 3, 10), DateTime(2025, 3, 19));

    test('the previous period is the days right before it', () {
      final (start, end) = period.getPrevDates();

      expect(start, DateTime(2025, 2, 28));
      expect(end, endOfDay(2025, 3, 9));
    });

    test('the next period is the days right after it', () {
      final (start, end) = period.getNextDates();

      expect(start, DateTime(2025, 3, 20));
      expect(end, endOfDay(2025, 3, 29));
    });

    test('a range of one day moves by one day', () {
      final (start, end) = range(
        DateTime(2025, 3, 10),
        DateTime(2025, 3, 10),
      ).getPrevDates();

      expect(start, DateTime(2025, 3, 9));
      expect(end, endOfDay(2025, 3, 9));
    });
  });
}
