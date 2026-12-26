import 'package:collection/collection.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/services/statement_import/models/extracted_row.dart';
import 'package:nitido/core/services/statement_import/models/matching_result.dart';

class MatchingEngine {
  MatchingEngine({TransactionService? transactionService})
    : _transactionService = transactionService ?? TransactionService.instance;

  final TransactionService _transactionService;

  Future<List<MatchingResult>> matchRows({
    required String accountId,
    required List<ExtractedRow> rows,
    required DateTime? trackedSince,
  }) async {
    if (rows.isEmpty) return const [];

    final days = rows.map((r) => _day(r.date)).sorted((a, b) => a - b);

    final existing = await _transactionService
        .getTransactions(
          filters: TransactionFilterSet(
            accountsIDs: [accountId],
            minDate: DateTime(1970, 1, days.first),
            maxDate: DateTime(1970, 1, days.last + 3),
          ),
        )
        .first;

    final candidates =
        existing
            // The bank did move the money, so it still has to be registered
            .where((tx) => tx.status != TransactionStatus.voided)
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    final matches = <String, ({String transactionId, bool isOnOtherDay})>{};

    // Banks can register a purchase the next day, but a transaction of the same
    // day always goes first, whatever the order of the rows is
    for (final distance in [0, 1]) {
      for (final row in rows) {
        if (matches.containsKey(row.id)) continue;

        final amount = row.kind == 'income' ? row.amount : -row.amount;
        final match = candidates.firstWhereOrNull(
          (tx) =>
              (_day(tx.date) - _day(row.date)).abs() == distance &&
              (_amountIn(accountId, tx) - amount).abs() < 0.005,
        );

        if (match != null) {
          candidates.remove(match);
          matches[row.id] = (
            transactionId: match.id,
            isOnOtherDay: distance > 0,
          );
        }
      }
    }

    return [
      for (final row in rows)
        MatchingResult(
          row: row,
          existsInApp: matches.containsKey(row.id),
          isPreFresh: trackedSince != null && row.date.isBefore(trackedSince),
          matchedTransactionId: matches[row.id]?.transactionId,
          isOnOtherDay: matches[row.id]?.isOnOtherDay ?? false,
        ),
    ];
  }

  /// Number of days since 1970, without time zones or daylight saving time
  static int _day(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// What a transaction adds to the balance of the account
  static double _amountIn(String accountId, MoneyTransaction tx) {
    if (!tx.type.isTransfer) return tx.value;

    return tx.receivingAccount?.id == accountId
        ? (tx.valueInDestiny ?? tx.value).abs()
        : -tx.value.abs();
  }
}
