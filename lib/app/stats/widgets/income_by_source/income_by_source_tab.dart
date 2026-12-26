import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/stats/widgets/income_by_source/income_breakdown_table.dart';
import 'package:nitido/app/stats/widgets/income_by_source/income_pie_chart.dart';
import 'package:nitido/app/stats/widgets/income_by_source/income_source.dart';
import 'package:nitido/app/stats/widgets/income_by_source/income_stacked_bar_chart.dart';
import 'package:nitido/app/stats/widgets/income_by_source/source_dimension_toggle.dart';
import 'package:nitido/core/database/services/transaction/balance_changes.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Main widget for the "Ingresos" (Income) tab in StatsPage.
/// Shows a scrollable composition of KPI, stacked bar chart, pie chart,
/// and detailed breakdown table, with a toggle for tag vs category dimension.
class IncomeBySourceTab extends StatefulWidget {
  const IncomeBySourceTab({
    super.key,
    required this.filters,
    required this.dateRangeService,
  });

  final TransactionFilterSet filters;
  final DatePeriodState dateRangeService;

  @override
  State<IncomeBySourceTab> createState() => _IncomeBySourceTabState();
}

class _IncomeBySourceTabState extends State<IncomeBySourceTab> {
  BreakdownDimension _dimension = BreakdownDimension.tag;

  /// Shared by all the cards, to read the transactions only once
  late Stream<List<MoneyTransaction>> _transactions;

  static TransactionFilterSet _incomeFilters(IncomeBySourceTab widget) =>
      widget.filters.onlyCounted.copyWith(
        transactionTypes: [TransactionType.income],
        minDate: widget.dateRangeService.startDate,
        maxDate: widget.dateRangeService.endDate,
      );

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  @override
  void didUpdateWidget(covariant IncomeBySourceTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_incomeFilters(oldWidget) != _incomeFilters(widget)) {
      _loadTransactions();
    }
  }

  void _loadTransactions() {
    _transactions = TransactionService.instance.getTransactions(
      filters: _incomeFilters(widget),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: StreamBuilder(
        stream: _transactions,
        builder: (context, snapshot) {
          final transactions = snapshot.data;
          final sources = transactions == null
              ? null
              : groupIncomeBySource(transactions, _dimension);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Center(
                child: SourceDimensionToggle(
                  value: _dimension,
                  onChanged: (d) => setState(() => _dimension = d),
                ),
              ),
              CardWithHeader(
                title: t.stats.income_total,
                body: _TotalIncomeKPI(transactions: transactions),
              ),
              CardWithHeader(
                title: t.stats.income_evolution,
                bodyPadding: const EdgeInsets.only(
                  bottom: 12,
                  top: 16,
                  right: 16,
                ),
                body: IncomeStackedBarChart(
                  transactions: transactions,
                  dimension: _dimension,
                  dateRange: widget.dateRangeService,
                ),
              ),
              CardWithHeader(
                title: _dimension == BreakdownDimension.tag
                    ? t.stats.by_tags
                    : t.stats.by_categories,
                body: IncomePieChart(sources: sources),
              ),
              CardWithHeader(
                title: t.stats.income_breakdown,
                body: IncomeBreakdownTable(sources: sources),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Displays the total income amount for the filtered period as a prominent KPI.
class _TotalIncomeKPI extends StatelessWidget {
  const _TotalIncomeKPI({required this.transactions});

  /// Null while loading
  final List<MoneyTransaction>? transactions;

  @override
  Widget build(BuildContext context) {
    final transactions = this.transactions;

    if (transactions == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: LinearProgressIndicator(),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Center(
        child: CurrencyDisplayer(
          amountToConvert: transactions
              .map((tx) => tx.currentValueInPreferredCurrency ?? 0.0)
              .sum,
          integerStyle: Theme.of(context).textTheme.headlineMedium!.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
