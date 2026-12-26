import 'dart:convert';

import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:nitido/core/models/date-utils/period_type.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';

part 'date_period.g.dart';

@CopyWith()
class DatePeriod {
  final PeriodType periodType;

  final Periodicity periodicity;
  final int lastDays;

  final (DateTime?, DateTime?) customDateRange;

  const DatePeriod({
    required this.periodType,
    this.periodicity = Periodicity.month,
    this.lastDays = 7,
    this.customDateRange = (null, null),
  });

  const DatePeriod.withPeriods(Periodicity periodicity)
    : this(periodType: PeriodType.cycle, periodicity: periodicity);

  const DatePeriod.lastDays(int days)
    : this(periodType: PeriodType.lastDays, lastDays: days);

  const DatePeriod.allTime() : this(periodType: PeriodType.allTime);

  const DatePeriod.customRange(DateTime? start, DateTime? end)
    : this(periodType: PeriodType.dateRange, customDateRange: (start, end));

  String toJson() => jsonEncode({
    'type': periodType.name,
    'periodicity': periodicity.name,
    'lastDays': lastDays,
    'start': customDateRange.$1?.toIso8601String(),
    'end': customDateRange.$2?.toIso8601String(),
  });

  /// The period saved by [toJson], or null when this version does not
  /// understand it.
  static DatePeriod? tryFromJson(String? json) {
    if (json == null) return null;

    DateTime? date(Object? text) =>
        text == null ? null : DateTime.parse(text as String);

    try {
      final map = jsonDecode(json) as Map<String, dynamic>;

      return DatePeriod(
        periodType: PeriodType.values.byName(map['type'] as String),
        periodicity: Periodicity.values.byName(map['periodicity'] as String),
        lastDays: map['lastDays'] as int,
        customDateRange: (date(map['start']), date(map['end'])),
      );
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    } on TypeError {
      return null;
    }
  }

  @override
  String toString() {
    return 'DatePeriod(periodType: $periodType)';
  }
}
