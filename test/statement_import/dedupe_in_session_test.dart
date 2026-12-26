import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/services/statement_import/dedupe_in_session.dart';
import 'package:nitido/core/services/statement_import/models/extracted_row.dart';

ExtractedRow _row(
  String id, {
  double amount = 50,
  Duration time = Duration.zero,
  String description = 'Pago',
  String kind = 'expense',
  double? confidence,
}) => ExtractedRow(
  id: id,
  amount: amount,
  kind: kind,
  date: DateTime.utc(2025).add(time),
  description: description,
  confidence: confidence,
);

void main() {
  List<String> merge(List<List<ExtractedRow>> images, {int hidden = 0}) {
    final result = mergeImageRows(images);
    expect(result.collisions, hidden);
    return result.rows.map((r) => r.id).toList();
  }

  test('keeps the movements repeated within an image', () {
    expect(
      merge([
        [_row('a'), _row('b'), _row('c')],
      ]),
      ['a', 'b', 'c'],
    );
  });

  test('removes the movements that another image already has', () {
    expect(
      merge([
        [_row('a'), _row('b')],
        [_row('c'), _row('d'), _row('e'), _row('f', amount: 20)],
      ], hidden: 2),
      ['a', 'b', 'e', 'f'],
    );
  });

  test('collapses the same movement within the same 4h', () {
    expect(
      merge([
        [_row('a')],
        [_row('b', time: const Duration(hours: 3, minutes: 59))],
      ], hidden: 1),
      ['a'],
    );
    expect(
      merge([
        [_row('a')],
        [_row('b', time: const Duration(hours: 4, minutes: 1))],
      ]),
      ['a', 'b'],
    );
  });

  test('the amount, the direction and the counterparty tell them apart', () {
    expect(
      merge([
        [_row('a')],
        [
          _row('b', amount: 50.01),
          _row('c', kind: 'income'),
          _row('d', description: 'Compra'),
        ],
      ]),
      ['a', 'b', 'c', 'd'],
    );
  });

  test('neither the case nor the type of expense do it', () {
    expect(
      merge([
        [_row('a', description: 'COMISION')],
        [_row('b', description: 'Comision ', kind: 'fee')],
      ], hidden: 1),
      ['a'],
    );
  });

  test('the one with the highest confidence is kept, in its place', () {
    expect(
      merge([
        [_row('a', confidence: 0.5), _row('b', amount: 1)],
        [_row('c', confidence: 0.9)],
      ], hidden: 1),
      ['c', 'b'],
    );
  });
}
