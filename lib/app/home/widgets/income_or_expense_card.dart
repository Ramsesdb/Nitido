import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/home/dashboard_widgets/dashboard_scope.dart';
import 'package:nitido/app/home/widgets/converted_amount.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/currency/currency_display_policy.dart';
import 'package:nitido/core/models/currency/currency_display_policy_resolver.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:rxdart/rxdart.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../core/models/transaction/transaction_type.enum.dart';

/// The income or the expense of a period, for the header of the dashboard.
///
/// With [DualMode] it shows the total in both currencies.
class IncomeOrExpenseCard extends StatefulWidget {
  const IncomeOrExpenseCard({
    super.key,
    required this.type,
    required this.periodState,
    required this.labelStyle,
    this.filters,
    this.isLoading = false,
    this.refreshTick = 0,
  });

  final TransactionType type;

  final DatePeriodState periodState;

  final TransactionFilterSet? filters;

  final TextStyle? labelStyle;

  /// Whether the [filters] are still unknown. Nothing is shown meanwhile.
  final bool isLoading;

  /// See [DashboardScope.refreshTick].
  final int refreshTick;

  @override
  State<IncomeOrExpenseCard> createState() => _IncomeOrExpenseCardState();
}

class _IncomeOrExpenseCardState extends State<IncomeOrExpenseCard> {
  /// The dates of [_amounts]. A period like "this month" has other dates when
  /// the month changes, even if the [DatePeriodState] is the same.
  late (DateTime?, DateTime?) _dates = widget.periodState.getDates();

  /// The amount in each of the currencies of the policy
  late Stream<List<(String currencyCode, ConvertedAmount)>> _amounts =
      _getAmounts();

  Stream<List<(String, ConvertedAmount)>> _getAmounts() => Rx.combineLatest3(
    TransactionService.instance.getTransactionsNativeBalance(
      filters: TransactionFilterSet(
        accountsIDs: widget.filters?.accountsIDs,
        categoriesIds: widget.filters?.categoriesIds,
        minDate: _dates.$1,
        maxDate: _dates.$2,
        transactionTypes: [widget.type],
      ),
    ),
    ExchangeRateService.instance.watchRates(),
    CurrencyDisplayPolicyResolver.instance.watch(),
    (balance, rates, policy) => [
      for (final currency in policy.displayCurrencies())
        (
          currency,
          rates.convertAll(
            balance,
            to: currency,
            source: appStateSettings[SettingKey.preferredRateSource],
          ),
        ),
    ],
  );

  @override
  void didUpdateWidget(IncomeOrExpenseCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    const equality = DeepCollectionEquality();

    List<Object?> query(IncomeOrExpenseCard widget) => [
      widget.type,
      widget.refreshTick,
      widget.filters?.accountsIDs?.toList(),
      widget.filters?.categoriesIds?.toList(),
    ];

    final dates = widget.periodState.getDates();

    if (dates != _dates || !equality.equals(query(oldWidget), query(widget))) {
      _dates = dates;
      _amounts = _getAmounts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: widget.type.color(context),
              borderRadius: BorderRadius.circular(80),
            ),
            child: Icon(
              widget.type.icon,
              color: Theme.of(context).colorScheme.surface,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.type.displayName(context),
                  style: widget.labelStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                StreamBuilder(
                  stream: widget.isLoading ? null : _amounts,
                  builder: (context, snapshot) {
                    final amounts = snapshot.data;

                    if (amounts == null || widget.isLoading) {
                      return const Skeletonizer(
                        child: Bone(width: 72, height: 24),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (index, (code, amount)) in amounts.indexed)
                          ConvertedAmountText(
                            amount: (
                              total: amount.total.abs(),
                              missingCurrencies: amount.missingCurrencies,
                            ),
                            currencyCode: code,
                            prefix: index == 0 ? null : '≈ ',
                            compactView: true,
                            showDecimals: false,
                            integerStyle: index == 0
                                ? TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w300,
                                    color: colors.onHeader,
                                  )
                                : TextStyle(
                                    fontSize: 11,
                                    color: colors.onHeaderSubtle,
                                  ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
