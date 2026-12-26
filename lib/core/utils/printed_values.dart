/// Reads an amount as it is printed in a receipt or a bank statement, where
/// the thousands can be separated by dots, commas, spaces or apostrophes:
/// `1.500`, `1.500,00`, `1,500.00`, `1 500,00` or `Bs. 12,5`.
///
/// Returns null if there is something else that could be part of the amount.
double? parsePrintedAmount(String raw) {
  final match = RegExp(
    r"-?\s*(?:[1-9]\d{0,2}(?:[\s'’]\d{3})+(?!\d)(?:[.,]\d+)?|\d[\d.,]*)",
  ).firstMatch(raw);
  if (match == null || raw.contains(RegExp(r'\d'), match.end)) return null;

  var value = match.group(0)!.replaceAll(RegExp(r"[\s'’]|[.,]+$"), '');

  final comma = value.lastIndexOf(',');
  final dot = value.lastIndexOf('.');

  if (comma >= 0 && dot >= 0) {
    // The last one is the decimal separator
    value = comma > dot
        ? value.replaceAll('.', '').replaceAll(',', '.')
        : value.replaceAll(',', '');
  } else if (RegExp(r'^-?[1-9]\d{0,2}([.,]\d{3})+$').hasMatch(value)) {
    value = value.replaceAll(RegExp('[.,]'), '');
  } else {
    value = value.replaceAll(',', '.');
  }

  return double.tryParse(value);
}

/// Reads `yyyy-MM-dd`, `dd/MM/yyyy`, `dd/MM/yy` and, when the day of the
/// document is known ([writtenOn]), `dd/MM`, which is the most recent one that
/// is not later. The time is optional, and it is the one printed.
///
/// Returns null if it can not be read or if the date does not exist.
DateTime? parsePrintedDate(String raw, {DateTime? writtenOn}) {
  const time = r'(?:\D+?(\d{1,2}):(\d{2})(?::\d{2}(?:\.\d+)?)?\s*([ap])?.*)?$';

  int number(RegExpMatch match, int group) =>
      int.parse(match.group(group) ?? '0');

  DateTime? build(int year, int month, int day, RegExpMatch match, int group) {
    var hour = number(match, group);
    final suffix = match.group(group + 2)?.toLowerCase();
    if (suffix == 'p' && hour < 12) hour += 12;
    if (suffix == 'a' && hour == 12) hour = 0;

    final date = DateTime(year, month, day, hour, number(match, group + 1));

    // DateTime turns the 31st of April into the 1st of May
    return date.month == month && date.day == day ? date : null;
  }

  final text = raw.trim();

  final iso = RegExp(
    r'^(\d{4})[-/](\d{1,2})[-/](\d{1,2})' + time,
    caseSensitive: false,
  ).firstMatch(text);
  if (iso != null) {
    return build(number(iso, 1), number(iso, 2), number(iso, 3), iso, 4);
  }

  final local = RegExp(
    r'^(\d{1,2})[-/.](\d{1,2})(?:[-/.](\d{4}|\d{2}))?(?!\d)' + time,
    caseSensitive: false,
  ).firstMatch(text);
  if (local == null) return null;

  final day = number(local, 1);
  final month = number(local, 2);

  if (local.group(3) != null) {
    final year = number(local, 3);
    return build(year < 100 ? 2000 + year : year, month, day, local, 4);
  }

  if (writtenOn == null) return null;

  final limit = DateTime(writtenOn.year, writtenOn.month, writtenOn.day + 1);
  final date = build(writtenOn.year, month, day, local, 4);

  return date != null && date.isBefore(limit)
      ? date
      : build(writtenOn.year - 1, month, day, local, 4);
}
