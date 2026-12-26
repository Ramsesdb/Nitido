import 'dart:math';

import 'package:flutter/material.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/extensions/lists.extensions.dart';
import 'package:nitido/core/presentation/widgets/animated_progress_bar.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/headline_amount.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../core/models/transaction/transaction_type.enum.dart';

class IncomeExpenseComparason extends StatelessWidget {
  const IncomeExpenseComparason({
    super.key,
    this.startDate,
    this.endDate,
    this.filters = const TransactionFilterSet(),
  });

  final DateTime? startDate;
  final DateTime? endDate;

  final TransactionFilterSet filters;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.general.balance,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colors.onSurfaceVariant,
          ),
        ),
        StreamBuilder(
          stream: TransactionService.instance.getTransactionsValueBalance(
            filters: filters.copyWith(minDate: startDate, maxDate: endDate),
          ),
          builder: (context, snapshot) {
            return Skeletonizer(
              enabled: !snapshot.hasData,
              child: HeadlineAmount(amount: snapshot.data ?? 22),
            );
          },
        ),
        const SizedBox(height: 4),
        StreamBuilder(
          stream: Rx.combineLatest2(
            TransactionService.instance.getTransactionsValueBalance(
              filters: filters.copyWith(
                transactionTypes: [
                  TransactionType.income,
                ].intersectionWithNullable(filters.transactionTypes).toList(),
                minDate: startDate,
                maxDate: endDate,
              ),
            ),
            TransactionService.instance.getTransactionsValueBalance(
              filters: filters.copyWith(
                transactionTypes: [
                  TransactionType.expense,
                ].intersectionWithNullable(filters.transactionTypes).toList(),
                minDate: startDate,
                maxDate: endDate,
              ),
            ),
            (a, b) => [a, b],
          ),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const LinearProgressIndicator();
            }

            final income = snapshot.data![0];
            final expense = snapshot.data![1] * -1;

            return Column(
              children: [
                IncomeExpenseTile(
                  type: TransactionType.income,
                  value: income,
                  total: income + expense,
                ),
                IncomeExpenseTile(
                  type: TransactionType.expense,
                  value: expense,
                  total: income + expense,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class IncomeExpenseTile extends StatelessWidget {
  const IncomeExpenseTile({
    super.key,
    required this.value,
    required this.total,
    required this.type,
  });

  final TransactionType type;
  final double value;
  final double total;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final color = type.color(context);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(type.icon, size: 20, color: color),
      ),
      title: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Text(
              type == TransactionType.expense
                  ? t.transaction.types.expense(n: 1)
                  : t.transaction.types.income(n: 1),
            ),
          ),
          CurrencyDisplayer(
            amountToConvert: value,
            integerStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: AnimatedProgressBar(
          value: total > 0 ? max(value / total, 0) : 0,
          radius: 99,
          width: 6,
          color: color,
        ),
      ),
    );
  }
}
