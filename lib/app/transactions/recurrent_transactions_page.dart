import 'package:collection/collection.dart';
import 'package:drift/drift.dart' show OrderBy, OrderingTerm;
import 'package:flutter/material.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/transactions/widgets/transaction_list.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_tile.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/extensions/padding.extension.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';

/// The transactions that Hidden Mode lets see, and the filters that find them.
typedef _VisibleTransactions = ({
  TransactionFilterSet filters,
  List<MoneyTransaction> list,
});

class RecurrentTransactionPage extends StatefulWidget {
  const RecurrentTransactionPage({super.key});

  @override
  State<RecurrentTransactionPage> createState() =>
      _RecurrentTransactionPageState();
}

class _RecurrentTransactionPageState extends State<RecurrentTransactionPage> {
  Periodicity periodicity = Periodicity.month;

  /// Type of the transactions to display, or null to display all of them
  TransactionType? type;

  late Stream<_VisibleTransactions> _transactions = _getTransactions();

  Stream<_VisibleTransactions> _getTransactions() => HiddenModeService.instance
      .applyTo(
        TransactionFilterSet(
          isRecurrent: true,
          transactionTypes: type == null ? null : [type!],
        ),
      )
      .switchMap(
        (filters) => TransactionService.instance
            .getTransactions(filters: filters)
            .map((list) => (filters: filters, list: list)),
      );

  /// The next payments go first
  static OrderBy _orderByDate(
    Transactions transaction,
    Accounts _,
    Currencies _,
    Accounts _,
    Currencies _,
    Categories _,
    Categories _,
  ) => OrderBy([OrderingTerm.asc(transaction.date)]);

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder(
      stream: _transactions,
      builder: (context, snapshot) => _buildPage(context, t, snapshot.data),
    );
  }

  Widget _buildPage(
    BuildContext context,
    Translations t,
    _VisibleTransactions? visible,
  ) {
    final transactions = visible?.list ?? const <MoneyTransaction>[];
    final balances = {
      for (final transaction in transactions)
        transaction: transaction.getUnifiedBalanceForAPeriod(
          periodicity: periodicity,
        ),
    };
    final total = balances.values.nonNulls.sum;
    final currenciesWithoutRate = {
      for (final MapEntry(key: transaction, value: balance) in balances.entries)
        if (balance == null) transaction.account.currencyId,
    };

    return PageFramework(
      title: t.recurrent_transactions.title,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: SegmentedButton<TransactionType?>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: null,
                  label: Text(t.recurrent_transactions.all),
                ),
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text(t.transaction.types.expense(n: 10)),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text(t.transaction.types.income(n: 10)),
                ),
              ],
              selected: {type},
              onSelectionChanged: (selection) => setState(() {
                type = selection.single;
                _transactions = _getTransactions();
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              '${transactions.length} '
              '${t.transaction.display(n: transactions.length)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: visible == null
                ? const SizedBox()
                : TransactionListComponent(
                    filters: visible.filters,
                    orderBy: _orderByDate,
                    showGroupDivider: false,
                    isScrollable: true,
                    separateUpcoming: false,
                    tileBuilder: (transaction) => TransactionListTile(
                      transaction: transaction,
                      heroTag:
                          'recurrent-transactions-page__tr-icon-${transaction.id}',
                      periodicityInfo: periodicity,
                    ),
                    onEmptyList: Center(
                      child: NoResults(
                        title: t.general.empty_warn,
                        description: t.recurrent_transactions.empty,
                      ),
                    ),
                  ),
          ),
          //
          // --------**---------- FOOTER ----------**---------
          //
          const Divider(endIndent: 16, indent: 16),
          Padding(
            padding: const EdgeInsets.all(16).withSafeBottom(context),
            child: Card(
              clipBehavior: Clip.hardEdge,
              child: InkWell(
                onTap: () {
                  periodicity =
                      Periodicity.values.firstWhereOrNull(
                        (element) => element.index == periodicity.index + 1,
                      ) ??
                      Periodicity.day;

                  setState(() {});
                },
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(switch (type) {
                              TransactionType.expense =>
                                t.recurrent_transactions.total_expense_title,
                              TransactionType.income =>
                                t.recurrent_transactions.total_income_title,
                              _ => t.recurrent_transactions.total_balance_title,
                            }, style: Theme.of(context).textTheme.titleMedium!),
                            Text(
                              t.recurrent_transactions.total_expense_descr,
                              style: Theme.of(context).textTheme.labelSmall!
                                  .copyWith(fontWeight: FontWeight.w300),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            spacing: 6,
                            children: [
                              CurrencyDisplayer(
                                amountToConvert: total,
                                compactView:
                                    total > 10000000000 ||
                                    !BreakPoint.of(
                                      context,
                                    ).isLargerOrEqualTo(BreakpointID.xl),
                                integerStyle: Theme.of(
                                  context,
                                ).textTheme.titleLarge!,
                              ),
                              if (currenciesWithoutRate.isNotEmpty)
                                Tooltip(
                                  message: t.currencies.missing_rate(
                                    currencies: currenciesWithoutRate.join(
                                      ', ',
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.info_outline,
                                    size: 16,
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            t.general.time.ranges.each_range(
                              n: 1,
                              range: periodicity
                                  .periodText(context, isPlural: false)
                                  .toLowerCase(),
                            ),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                      const Icon(Icons.swap_vert_rounded),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
