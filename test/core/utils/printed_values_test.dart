import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/utils/printed_values.dart';

void main() {
  test('reads the amounts with any thousands separator', () {
    const amounts = {
      '1.500': 1500,
      '1.500,00': 1500,
      '1,500.00': 1500,
      '1.234.567,89': 1234567.89,
      'Bs. 12,5': 12.5,
      '12.50': 12.5,
      '0,125': 0.125,
      '-300,10': -300.1,
      '1500.': 1500,
      '1 234,56': 1234.56,
      'Bs 12 500,00': 12500,
      '1\u00A0234\u202F567,8': 1234567.8,
      "1'234.56": 1234.56,
      '-1 500': -1500,
      '1.500,00 Bs.': 1500,
    };

    for (final MapEntry(key: text, value: amount) in amounts.entries) {
      expect(parsePrintedAmount(text), amount, reason: text);
    }

    // Half of the number would be another amount
    for (final text in ['sin monto', '1 23', '12 500 00', '1500 / 2']) {
      expect(parsePrintedAmount(text), isNull, reason: text);
    }
  });

  test('reads the dates that have a year', () {
    expect(parsePrintedDate('2026-04-21'), DateTime(2026, 4, 21));
    expect(
      parsePrintedDate('2026-04-21T14:32:10.000Z'),
      DateTime(2026, 4, 21, 14, 32),
    );
    expect(
      parsePrintedDate('21/04/2026 02:32 p.m.'),
      DateTime(2026, 4, 21, 14, 32),
    );
    expect(parsePrintedDate('21-04-26'), DateTime(2026, 4, 21));
  });

  test('does not invent a date', () {
    for (final text in ['', 'ayer', '31/04/2026', '04/21/2026', '10/04']) {
      expect(parsePrintedDate(text), isNull, reason: text);
    }
  });

  test('without a year, it is the last one that has already happened', () {
    DateTime? read(String text, DateTime writtenOn) =>
        parsePrintedDate(text, writtenOn: writtenOn);

    expect(read('10/04', DateTime(2026, 12, 26)), DateTime(2026, 4, 10));
    expect(read('28/12', DateTime(2027, 1, 5)), DateTime(2026, 12, 28));
    expect(read('05/01', DateTime(2027, 1, 5, 8)), DateTime(2027, 1, 5));
    expect(read('29/02', DateTime(2025, 1, 5)), DateTime(2024, 2, 29));
  });
}
