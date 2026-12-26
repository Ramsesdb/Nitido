import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/stats/widgets/income_by_source/income_source.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Detailed breakdown table showing amount + percentage per source,
/// ordered by amount descending.
class IncomeBreakdownTable extends StatelessWidget {
  const IncomeBreakdownTable({super.key, required this.sources});

  /// Null while loading
  final List<IncomeSource>? sources;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final sources = this.sources;

    if (sources == null) return const LinearProgressIndicator();

    if (sources.isEmpty) {
      return Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Text(t.general.insufficient_data, textAlign: TextAlign.center),
      );
    }

    final total = sources.map((e) => e.value).sum;

    return ListView.builder(
      itemCount: sources.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final source = sources[index];

        return ListTile(
          leading: source.icon(context, size: 20),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text(source.name)),
              CurrencyDisplayer(amountToConvert: source.value),
            ],
          ),
          subtitle: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${source.numberOfTransactions} ${t.transaction.display(n: source.numberOfTransactions)}'
                    .toLowerCase(),
              ),
              Text(
                NumberFormat.decimalPercentPattern(
                  decimalDigits: 1,
                ).format(total > 0 ? source.value / total : 0),
              ),
            ],
          ),
        );
      },
    );
  }
}
