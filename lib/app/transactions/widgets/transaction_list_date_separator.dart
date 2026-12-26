import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/title_and_amount.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:skeletonizer/skeletonizer.dart';

class TransactionListDateSeparator extends StatelessWidget {
  const TransactionListDateSeparator({
    super.key,
    required this.filters,
    required this.date,
  });

  final TransactionFilterSet filters;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    final isFutureDate = date.isAfter(DateTime.now());

    return Opacity(
      opacity: isFutureDate ? 0.5 : 1.0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.only(top: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Theme.of(
                context,
              ).colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
        ),
        // A big total goes below the date
        child: TitleAndAmount(
          titleShare: 1,
          spacing: 12,
          crossAxisAlignment: CrossAxisAlignment.end,
          title: DefaultTextStyle(
            style: Theme.of(context).textTheme.labelMedium!,
            child: Row(
              spacing: 8,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  DateFormat.d().format(date),
                  style: TextStyle(fontSize: 26),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      (DateUtils.isSameDay(date, DateTime.now())
                              ? t.general.today
                              : DateFormat.EEEE().format(date))
                          .toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(DateFormat.yMMMM().format(date)),
                  ],
                ),
              ],
            ),
          ),
          amount: isFutureDate
              ? const SizedBox.shrink()
              : StreamBuilder(
                  // The row is reused when the list changes: never show the
                  // total of another day
                  key: ValueKey((DateUtils.dateOnly(date), filters)),
                  stream: TransactionService.instance
                      .getTransactionsValueBalance(
                        filters: filters.copyWith(
                          minDate: DateTime(date.year, date.month, date.day),
                          maxDate: DateTime(
                            date.year,
                            date.month,
                            date.day + 1,
                          ),
                        ),
                      ),
                  builder: (context, snapshot) {
                    final partialBalance = snapshot.data;
                    if (partialBalance == null) {
                      return const Skeletonizer(
                        child: Bone(width: 60, height: 16),
                      );
                    }

                    return CurrencyDisplayer(
                      amountToConvert: partialBalance,
                      integerStyle: Theme.of(context).textTheme.labelLarge!
                          .copyWith(fontWeight: FontWeight.w700),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
