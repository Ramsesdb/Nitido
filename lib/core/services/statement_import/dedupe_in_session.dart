import 'package:nitido/core/services/statement_import/models/extracted_row.dart';

class DedupeResult {
  final List<ExtractedRow> rows;
  final int collisions;

  const DedupeResult({required this.rows, required this.collisions});
}

const int _bucketMs = 4 * 3600 * 1000;

String _buildKey(ExtractedRow r) {
  final sign = r.kind == 'income' ? '+' : '-';
  final amount = r.amount.abs().toStringAsFixed(2);
  final bucket = r.date.millisecondsSinceEpoch ~/ _bucketMs;
  final counterparty = r.description.toLowerCase().trim();
  return '$sign$amount|$bucket|$counterparty';
}

/// Joins the rows of several captures of the same statement, which can overlap.
///
/// A bank can charge the same twice in a day, so the rows repeated within an
/// image are different movements. Only the ones that another image has too are
/// removed: each movement is kept as many times as in the image that has it the
/// most, with the rows of higher confidence.
DedupeResult mergeImageRows(List<List<ExtractedRow>> images) {
  final rows = <ExtractedRow>[];
  final positions = <String, List<int>>{};
  int collisions = 0;

  for (final image in images) {
    final timesInImage = <String, int>{};

    for (final row in image) {
      final key = _buildKey(row);
      final time = timesInImage.update(key, (n) => n + 1, ifAbsent: () => 0);
      final known = positions.putIfAbsent(key, () => []);

      if (time >= known.length) {
        known.add(rows.length);
        rows.add(row);
        continue;
      }

      collisions++;
      final position = known[time];
      if ((row.confidence ?? 0) > (rows[position].confidence ?? 0)) {
        rows[position] = row;
      }
    }
  }

  return DedupeResult(rows: rows, collisions: collisions);
}
