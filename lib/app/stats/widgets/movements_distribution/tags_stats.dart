import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/stats/widgets/movements_distribution/tr_distribution_chart_item.dart';
import 'package:nitido/app/stats/widgets/label_value_row.dart';
import 'package:nitido/core/database/services/tags/tags_service.dart';
import 'package:nitido/core/database/services/transaction/balance_changes.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/tags/tag.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class TagStats extends StatelessWidget {
  const TagStats({super.key, required this.filters});

  final TransactionFilterSet filters;

  TrDistributionChartItem<Tag> getTagInfo(
    Tag tag,
    List<MoneyTransaction> transactions,
  ) {
    transactions = transactions
        .where((element) => element.tags.any((elTag) => elTag.id == tag.id))
        .toList();

    return TrDistributionChartItem<Tag>(
      category: tag,
      transactions: transactions,
      value: transactions
          .map((e) => e.currentValueInPreferredCurrency ?? 0.0)
          .sum,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder(
      stream: TransactionService.instance.getTransactions(
        filters: filters.onlyCounted,
      ),
      builder: (context, trSnapshot) {
        if (!trSnapshot.hasData) {
          return const LinearProgressIndicator();
        }

        if (trSnapshot.data!.isEmpty) {
          return NoResults(
            showIllustration: false,
            icon: Icons.label_outline_rounded,
            description: t.general.insufficient_data,
          );
        }

        return StreamBuilder(
          stream: TagService.instance.getTags(),
          builder: (context, tagsSnapshot) {
            if (!tagsSnapshot.hasData) {
              return const LinearProgressIndicator();
            }

            final tags = tagsSnapshot.data!;

            final tagsInfo = tags
                .map((e) => getTagInfo(e, trSnapshot.data!))
                .where((element) => element.transactions.isNotEmpty)
                .toList();

            tagsInfo.sort((a, b) => a.value.compareTo(b.value));

            if (tags.isEmpty || tagsInfo.isEmpty) {
              return NoResults(
                showIllustration: false,
                icon: Icons.label_outline_rounded,
                description: tags.isEmpty
                    ? t.tags.empty_list
                    : t.general.insufficient_data,
              );
            }

            return ListView.builder(
              itemCount: tagsInfo.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final dataTag = tagsInfo[index];

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: LabelValueRow(
                    label: Text(dataTag.category.name),
                    value: CurrencyDisplayer(
                      amountToConvert: dataTag.value,
                      integerStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  subtitle: Text(
                    '${dataTag.transactions.length} ${t.transaction.display(n: dataTag.transactions.length)}'
                        .toLowerCase(),
                  ),
                  leading: dataTag.category.displayIcon(),
                );
              },
            );
          },
        );
      },
    );
  }
}
