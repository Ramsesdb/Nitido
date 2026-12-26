import 'package:collection/collection.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/stats/utils/common_axis_titles.dart';
import 'package:nitido/app/stats/widgets/income_by_source/income_source.dart';
import 'package:nitido/app/stats/widgets/income_by_source/source_dimension_toggle.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/extensions/date.extensions.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/date-utils/date_range_buckets.dart';
import 'package:nitido/core/models/date-utils/period_type.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/ui_number_formatter.dart';
import 'package:nitido/core/presentation/widgets/private_mode_builder.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Stacked bar chart that shows income evolution by time period,
/// with segments colored by tag or category.
class IncomeStackedBarChart extends StatefulWidget {
  const IncomeStackedBarChart({
    super.key,
    required this.transactions,
    required this.dimension,
    required this.dateRange,
  });

  /// Null while loading
  final List<MoneyTransaction>? transactions;
  final BreakdownDimension dimension;
  final DatePeriodState dateRange;

  @override
  State<IncomeStackedBarChart> createState() => _IncomeStackedBarChartState();
}

class _IncomeStackedBarChartState extends State<IncomeStackedBarChart> {
  int touchedBarGroupIndex = -1;

  final _currencyStream = CurrencyService.instance
      .ensureAndGetPreferredCurrency();

  List<PeriodBucket> _getBuckets(List<MoneyTransaction> transactions) {
    // Without the date of an end, use the ones of the transactions
    final dates = transactions
        .map((e) => e.date)
        .sorted((a, b) => a.compareTo(b));
    final isAllTime =
        widget.dateRange.datePeriod.periodType == PeriodType.allTime;

    final buckets = splitPeriod(
      widget.dateRange,
      start:
          widget.dateRange.startDate ??
          (isAllTime ? DateTime(dates.first.year) : dates.first.justDay()),
      end:
          widget.dateRange.endDate ??
          (isAllTime
              ? DateTime(dates.last.year + 1)
              : dates.last.justDay(dayOffset: 1)),
    );

    return isAllTime
        ? buckets
              .where((bucket) => dates.any((date) => bucket.contains(date)))
              .toList()
        : buckets;
  }

  @override
  Widget build(BuildContext context) {
    final transactions = widget.transactions;

    if (transactions == null || transactions.isEmpty) {
      return SizedBox(
        height: 300,
        child: Center(
          child: transactions == null
              ? const CircularProgressIndicator()
              : Text(
                  Translations.of(context).general.insufficient_data,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
        ),
      );
    }

    final buckets = _getBuckets(transactions);

    // The same order in all the bars
    final sourcesOrder = groupIncomeBySource(
      transactions,
      widget.dimension,
    ).map((source) => source.id).toList();

    return SizedBox(
      height: 300,
      child: PrivateModeBuilder(
        builder: (context, isInPrivateMode) => StreamBuilder(
          stream: _currencyStream,
          builder: (context, currencySnapshot) => _buildChart(
            barGroups: buckets
                .mapIndexed(
                  (index, bucket) => _buildBarGroup(
                    index,
                    groupIncomeBySource(
                          transactions
                              .where((tr) => bucket.contains(tr.date))
                              .toList(),
                          widget.dimension,
                        )
                        .where((source) => source.value > 0)
                        .sortedBy<num>(
                          (source) => sourcesOrder.indexOf(source.id),
                        ),
                    buckets.length,
                  ),
                )
                .toList(),
            shortTitles: buckets.map((b) => b.shortTitle).toList(),
            longTitles: buckets.map((b) => b.longTitle).toList(),
            currency: currencySnapshot.data,
            isInPrivateMode: isInPrivateMode,
          ),
        ),
      ),
    );
  }

  BarChartGroupData _buildBarGroup(
    int x,
    List<IncomeSource> slices,
    int totalBuckets,
  ) {
    final isTouched = touchedBarGroupIndex == x;
    final barWidth = (150 / totalBuckets).clamp(8.0, 28.0);

    if (slices.isEmpty) {
      return BarChartGroupData(
        x: x,
        barRods: [
          BarChartRodData(
            toY: 0,
            color: Colors.grey.withValues(alpha: 0.3),
            width: barWidth,
          ),
        ],
      );
    }

    final stackItems = <BarChartRodStackItem>[];
    double cumulative = 0;

    for (final slice in slices) {
      stackItems.add(
        BarChartRodStackItem(
          cumulative,
          cumulative + slice.value,
          isTouched ? slice.color.lighten(0.2) : slice.color,
        ),
      );
      cumulative += slice.value;
    }

    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: cumulative,
          rodStackItems: stackItems,
          width: barWidth * (isTouched ? 1.15 : 1),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(barWidth / 6),
            topRight: Radius.circular(barWidth / 6),
          ),
          color: Colors.transparent,
        ),
      ],
    );
  }

  Widget _buildChart({
    required List<BarChartGroupData> barGroups,
    required List<String> shortTitles,
    required List<String> longTitles,
    required CurrencyInDB? currency,
    required bool isInPrivateMode,
  }) {
    final ultraLightBorderColor = isAppInLightBrightness(context)
        ? Colors.black12
        : Colors.white12;

    final allZero = barGroups.every((g) => g.barRods.every((r) => r.toY == 0));

    return BarChart(
      BarChartData(
        maxY: allZero ? 10.2 : null,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            fitInsideVertically: true,
            fitInsideHorizontally: true,
            getTooltipColor: (spot) => Theme.of(context).colorScheme.surface,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              if (isInPrivateMode) return null;

              final title = groupIndex < longTitles.length
                  ? longTitles[groupIndex]
                  : '';

              final children = <TextSpan>[];
              for (final stackItem in rod.rodStackItems) {
                final amount = stackItem.toY - stackItem.fromY;
                if (amount <= 0) continue;
                children.add(const TextSpan(text: '\n'));
                children.add(
                  TextSpan(
                    text: '● ',
                    style: TextStyle(
                      color: stackItem.color,
                      fontSize: 12,
                      decoration: TextDecoration.none,
                    ),
                  ),
                );
                children.addAll(
                  UINumberFormatter.currency(
                    currency: currency,
                    amountToConvert: amount,
                  ).getTextSpanList(context),
                );
              }

              return BarTooltipItem(
                title,
                const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  decoration: TextDecoration.underline,
                ),
                textAlign: TextAlign.start,
                children: children,
              );
            },
          ),
          touchCallback: (event, barTouchResponse) {
            if (!event.isInterestedForInteractions ||
                barTouchResponse == null ||
                barTouchResponse.spot == null) {
              touchedBarGroupIndex = -1;
              return;
            }
            touchedBarGroupIndex = barTouchResponse.spot!.touchedBarGroupIndex;
            setState(() {});
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: axisTitlesSize(context, 22),
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= shortTitles.length) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    shortTitles[idx],
                    style: smallAxisTitleStyle(context),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value == meta.max) {
                  return Container();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: BlurBasedOnPrivateMode(
                    child: Text(
                      meta.formattedValue,
                      style: smallAxisTitleStyle(context),
                    ),
                  ),
                );
              },
              reservedSize: axisTitlesSize(context, 42),
            ),
          ),
          rightTitles: noAxisTitles,
          topTitles: noAxisTitles,
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            bottom: BorderSide(width: 1, color: ultraLightBorderColor),
          ),
        ),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) {
            return defaultGridLine(
              value,
            ).copyWith(strokeWidth: 0.5, color: ultraLightBorderColor);
          },
        ),
        barGroups: barGroups,
      ),
    );
  }
}
