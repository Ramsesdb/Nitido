import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/home/dashboard_widgets/dashboard_scope.dart';
import 'package:nitido/app/home/widgets/converted_amount.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/transaction/balance_changes.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/models/currency/currency_display_policy.dart';
import 'package:nitido/core/models/currency/currency_display_policy_resolver.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/presentation/widgets/trending_value.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// What is shown in the cards of the expense and of the income.
class IncomeExpenseLook {
  const IncomeExpenseLook({
    this.solidIcon = false,
    this.showEquivalent = true,
    this.showComparison = true,
  });

  final bool solidIcon;

  /// The total in the other currency of the dual mode.
  final bool showEquivalent;

  /// The change from the previous period.
  final bool showComparison;
}

/// The expense and the income of a period, side by side.
class IncomeExpenseCards extends StatelessWidget {
  const IncomeExpenseCards({
    super.key,
    required this.periodState,
    this.filters,
    this.isLoading = false,
    this.refreshTick = 0,
    this.look = const IncomeExpenseLook(),
  });

  final DatePeriodState periodState;
  final TransactionFilterSet? filters;
  final bool isLoading;
  final int refreshTick;
  final IncomeExpenseLook look;

  @override
  Widget build(BuildContext context) {
    Widget card(TransactionType type) => Expanded(
      child: IncomeOrExpenseCard(
        type: type,
        periodState: periodState,
        filters: filters,
        isLoading: isLoading,
        refreshTick: refreshTick,
        look: look,
      ),
    );

    // As tall as the tallest one
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [card(TransactionType.expense), card(TransactionType.income)],
      ),
    );
  }
}

typedef _Summary = ({
  /// The total in each of the currencies of the policy
  List<(String currencyCode, ConvertedAmount amount)> totals,

  /// How much it has changed from the same days of the previous period, as a
  /// fraction. Null when it can not be known.
  double? change,
});

/// The income or the expense of a period, in a card with its change from the
/// previous one. See [DatePeriodState.getComparisonDates].
///
/// With [DualMode] it shows the total in both currencies.
class IncomeOrExpenseCard extends StatefulWidget {
  const IncomeOrExpenseCard({
    super.key,
    required this.type,
    required this.periodState,
    this.filters,
    this.isLoading = false,
    this.refreshTick = 0,
    this.look = const IncomeExpenseLook(),
  });

  final TransactionType type;

  final DatePeriodState periodState;

  final TransactionFilterSet? filters;

  /// Whether the [filters] are still unknown. Nothing is shown meanwhile.
  final bool isLoading;

  /// See [DashboardScope.refreshTick].
  final int refreshTick;
  final IncomeExpenseLook look;

  @override
  State<IncomeOrExpenseCard> createState() => _IncomeOrExpenseCardState();
}

class _IncomeOrExpenseCardState extends State<IncomeOrExpenseCard> {
  /// The dates of [_summary]. A period like "this month" has other dates when
  /// the month changes, even if the [DatePeriodState] is the same.
  late ((DateTime?, DateTime?), ComparisonDates?) _dates = _getDates();

  late Stream<_Summary> _summary = _getSummary();

  ((DateTime?, DateTime?), ComparisonDates?) _getDates() =>
      (widget.periodState.getDates(), widget.periodState.getComparisonDates());

  Stream<_Summary> _getSummary() {
    final ((start, end), comparison) = _dates;

    return Rx.combineLatest3(
      // Both periods with a single query
      watchBalanceChanges(
        TransactionFilterSet(
          accountsIDs: widget.filters?.accountsIDs,
          categoriesIds: widget.filters?.categoriesIds,
          minDate: comparison?.previousStart ?? start,
          maxDate: end,
          transactionTypes: [widget.type],
        ),
      ),
      ExchangeRateService.instance.watchRates(),
      CurrencyDisplayPolicyResolver.instance.watch(),
      (changes, rates, policy) {
        Map<String, double> sum(DateTime? from, DateTime? to) {
          final result = <String, double>{};
          for (final change in changes) {
            if (from != null && change.date.isBefore(from)) continue;
            if (to != null && !change.date.isBefore(to)) continue;
            result.addAmount(change.currency, change.amount);
          }

          return result;
        }

        ConvertedAmount convert(
          Map<String, double> amounts,
          String currency, [
          DateTime? date,
        ]) {
          final converted = rates.convertAll(
            amounts,
            to: currency,
            source: appStateSettings[SettingKey.preferredRateSource],
            date: date,
            oldestIfMissing: date != null,
          );

          return (
            total: converted.total.abs(),
            missingCurrencies: converted.missingCurrencies,
          );
        }

        final currencies = policy.displayCurrencies();
        final total = sum(start, end);
        double? change;

        if (comparison != null) {
          // Each period with the rate of its last day, and the current one with
          // the rate of now
          DateTime? lastDay(DateTime end) => end.isAfter(DateTime.now())
              ? null
              : end.subtract(const Duration(milliseconds: 1));

          final current = convert(
            sum(comparison.start, comparison.end),
            currencies.first,
            lastDay(comparison.end),
          );
          final previous = convert(
            sum(comparison.previousStart, comparison.previousEnd),
            currencies.first,
            lastDay(comparison.previousEnd),
          );

          if (current.missingCurrencies.isEmpty &&
              previous.missingCurrencies.isEmpty &&
              previous.total >= 0.005) {
            change = (current.total - previous.total) / previous.total;
          }
        }

        return (
          totals: [
            for (final currency in currencies)
              (currency, convert(total, currency)),
          ],
          change: change,
        );
      },
    );
  }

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

    final dates = _getDates();

    if (dates != _dates || !equality.equals(query(oldWidget), query(widget))) {
      _dates = dates;
      _summary = _getSummary();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final typeColor = widget.type.color(context);

    return DecoratedBox(
      decoration: cardSurfaceDecoration(context),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: widget.look.solidIcon
                          ? typeColor
                          : typeColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      widget.type.icon,
                      color: widget.look.solidIcon
                          ? typeColor.getContrastColor()
                          : typeColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      widget.type.displayName(context).toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              StreamBuilder(
                stream: widget.isLoading ? null : _summary,
                builder: (context, snapshot) {
                  final summary = snapshot.data;

                  if (summary == null || widget.isLoading) {
                    return const Skeletonizer(
                      child: Bone(width: 72, height: 28),
                    );
                  }

                  return _buildSummary(context, summary);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context, _Summary summary) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, (code, amount))
            in summary.totals.take(widget.look.showEquivalent ? 2 : 1).indexed)
          ConvertedAmountText(
            amount: amount,
            currencyCode: code,
            prefix: index == 0 ? null : '≈ ',
            compactView: amount.total >= 1e6,
            showDecimals: false,
            integerStyle: index == 0
                ? TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurface,
                  )
                : TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            currencyStyle: index == 0
                ? TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colors.onSurfaceVariant,
                  )
                : null,
          ),
        if (summary.change case final change? when widget.look.showComparison)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TrendingValue(
              percentage: change,
              inverse: widget.type == TransactionType.expense,
              showPercentageDecimals: false,
              afterText: Translations.of(context).home.vs_previous,
              fontSize: 12,
            ),
          ),
      ],
    );
  }
}
