// ignore_for_file: unnecessary_brace_in_string_interps

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/transactions/widgets/transaction_list.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_tile.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/extensions/padding.extension.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class RecurrentTransactionPage extends StatefulWidget {
  const RecurrentTransactionPage({super.key});

  @override
  State<RecurrentTransactionPage> createState() =>
      _RecurrentTransactionPageState();
}

class _RecurrentTransactionPageState extends State<RecurrentTransactionPage> {
  Periodicity periodicity = Periodicity.month;

  final _filters = HiddenModeService.instance.applyTo(
    const TransactionFilterSet(isRecurrent: true),
  );

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return PageFramework(
      title: t.recurrent_transactions.title,
      body: StreamBuilder(
        stream: _filters,
        builder: (context, snapshot) => snapshot.hasData
            ? _buildBody(context, snapshot.data!)
            : const LinearProgressIndicator(),
      ),
    );
  }

  Widget _buildBody(BuildContext context, TransactionFilterSet filters) {
    final t = Translations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: StreamBuilder(
            stream: TransactionService.instance.countTransactions(
              filters: filters,
            ),
            builder: (context, snapshot) {
              final nOfRes = snapshot.data ?? 0;

              return Text(
                '${nOfRes} ${t.transaction.display(n: nOfRes)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              );
            },
          ),
        ),
        Expanded(
          child: TransactionListComponent(
            filters: filters,
            showGroupDivider: false,
            isScrollable: true,
            tileBuilder: (transaction) => TransactionListTile(
              transaction: transaction,
              heroTag: 'recurrent-transactions-page__tr-icon-${transaction.id}',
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
                          Text(
                            t.recurrent_transactions.total_expense_title,
                            style: Theme.of(context).textTheme.titleMedium!,
                          ),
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
                        StreamBuilder(
                          stream: TransactionService.instance
                              .getTransactions(filters: filters)
                              .map(
                                (event) => event
                                    .map(
                                      (transaction) =>
                                          transaction.getUnifiedMoneyForAPeriod(
                                            periodicity: periodicity,
                                          ),
                                    )
                                    .sum,
                              ),
                          initialData: 0.0,
                          builder: (context, snapshot) {
                            return CurrencyDisplayer(
                              amountToConvert: snapshot.data!,
                              compactView:
                                  snapshot.data! <= 10000000000 &&
                                      BreakPoint.of(
                                        context,
                                      ).isLargerOrEqualTo(BreakpointID.xl)
                                  ? false
                                  : true,
                              integerStyle: Theme.of(
                                context,
                              ).textTheme.titleLarge!,
                            );
                          },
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
    );
  }
}
