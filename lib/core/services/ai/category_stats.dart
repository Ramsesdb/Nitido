import 'package:collection/collection.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/services/ai/tools/ai_tool_data.dart';

typedef CategoryStats = ({
  double total,

  /// From the biggest amount to the smallest one
  List<({Category category, double amount})> categories,

  /// Currencies whose transactions could not be converted. They are not in the
  /// total.
  Set<String> currenciesWithoutRate,
});

/// Expenses, or incomes, by category in the preferred currency. Both are
/// positive: only a category with more refunds than expenses is negative.
///
/// It counts the same transactions as the statistics of the app.
Future<CategoryStats> getStatsByCategory({
  required DateTime from,
  required DateTime to,
  required TransactionType type,
  TransactionService? transactionService,
}) async {
  final transactions = await (transactionService ?? TransactionService.instance)
      .getTransactions(
        filters: TransactionFilterSet(
          minDate: from,
          maxDate: to,
          transactionTypes: [type],
          status: TransactionStatus.getStatusThatCountsForStats(null),
          isRecurrent: false,
          excludeAccountsIDs: (await readAccountsForAi()).hiddenIds,
        ),
      )
      .first;

  final amounts = <String, ({Category category, double amount})>{};
  final currenciesWithoutRate = <String>{};

  for (final transaction in transactions) {
    final category = transaction.category;
    final value = transaction.currentValueInPreferredCurrency;

    if (value == null) {
      currenciesWithoutRate.add(transaction.account.currency.code);
      continue;
    }
    if (category == null) continue;

    amounts[category.id] = (
      category: category,
      amount:
          (amounts[category.id]?.amount ?? 0) +
          (type == TransactionType.expense ? -value : value),
    );
  }

  return (
    total: amounts.values.map((stat) => stat.amount).sum,
    categories: amounts.values
        .where((stat) => stat.amount != 0)
        .sortedBy<num>((stat) => -stat.amount),
    currenciesWithoutRate: currenciesWithoutRate,
  );
}
