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
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/choice_pills.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/title_and_amount.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';
import 'package:skeletonizer/skeletonizer.dart';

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
    // Neither how many nor how much is known until the database answers
    final total = visible == null ? null : balances.values.nonNulls.sum;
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
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Center(
              child: ChoicePills<TransactionType?>(
                framed: true,
                options: [
                  ChoicePill(null, t.recurrent_transactions.all),
                  ChoicePill(
                    TransactionType.expense,
                    t.transaction.types.expense(n: 10),
                  ),
                  ChoicePill(
                    TransactionType.income,
                    t.transaction.types.income(n: 10),
                  ),
                ],
                selected: type,
                onSelected: (value) => setState(() {
                  type = value;
                  _transactions = _getTransactions();
                }),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              visible == null
                  ? ''
                  : '${transactions.length} '
                        '${t.transaction.display(n: transactions.length)}',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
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
          // With big texts it scrolls, to leave room for the list
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.4,
            ),
            child: SingleChildScrollView(
              child: _buildTotalCard(context, t, total, currenciesWithoutRate),
            ),
          ),
        ],
      ),
    );
  }

  /// The total of the period. Tapping it changes the period.
  Widget _buildTotalCard(
    BuildContext context,
    Translations t,
    double? total,
    Set<String> currenciesWithoutRate,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final decoration = cardSurfaceDecoration(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16).withSafeBottom(context),
      child: DecoratedBox(
        decoration: decoration,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: decoration.borderRadius,
          clipBehavior: Clip.antiAlias,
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
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        // With big texts the amount goes below the title
                        TitleAndAmount(
                          titleShare: 1,
                          spacing: 12,
                          title: Text(
                            switch (type) {
                              TransactionType.expense =>
                                t.recurrent_transactions.total_expense_title,
                              TransactionType.income =>
                                t.recurrent_transactions.total_income_title,
                              _ => t.recurrent_transactions.total_balance_title,
                            },
                            style: textTheme.titleMedium!.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          amount: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            spacing: 2,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 6,
                                children: [
                                  if (total == null)
                                    const Skeletonizer(
                                      child: Bone(width: 80, height: 24),
                                    )
                                  else
                                    CurrencyDisplayer(
                                      amountToConvert: total,
                                      compactView:
                                          total > 10000000000 ||
                                          !BreakPoint.of(
                                            context,
                                          ).isLargerOrEqualTo(BreakpointID.xl),
                                      integerStyle: textTheme.titleLarge!
                                          .copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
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
                                        color: colors.error,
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
                                style: textTheme.labelSmall!.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          t.recurrent_transactions.total_expense_descr,
                          style: textTheme.labelSmall!.copyWith(
                            fontWeight: FontWeight.w400,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.swap_vert_rounded, color: colors.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
