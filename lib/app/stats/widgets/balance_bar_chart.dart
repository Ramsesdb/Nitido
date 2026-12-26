import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/stats/utils/common_axis_titles.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/transaction/balance_changes.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/extensions/date.extensions.dart';
import 'package:nitido/core/extensions/lists.extensions.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/date-utils/date_range_buckets.dart';
import 'package:nitido/core/models/date-utils/period_type.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/ui_number_formatter.dart';
import 'package:nitido/core/presentation/widgets/private_mode_builder.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:rxdart/rxdart.dart';

import '../../../core/models/transaction/transaction_type.enum.dart';
import '../../../core/presentation/app_colors.dart';

class IncomeExpenseChartDataItem {
  List<double> income;
  List<double> expense;
  List<String> shortTitles;
  List<String> longTitles;

  IncomeExpenseChartDataItem({
    required this.income,
    required this.expense,
    required this.shortTitles,
    required this.longTitles,
  });
}

class BalanceBarChart extends StatefulWidget {
  const BalanceBarChart({
    super.key,
    required this.dateRange,
    this.filters = const TransactionFilterSet(),
  });

  final DatePeriodState dateRange;

  final TransactionFilterSet filters;

  @override
  State<BalanceBarChart> createState() => _BalanceBarChartState();
}

class _BalanceBarChartState extends State<BalanceBarChart> {
  int touchedBarGroupIndex = -1;
  int touchedRodDataIndex = -1;

  late Stream<IncomeExpenseChartDataItem> _dataStream;

  final _currencyStream = CurrencyService.instance
      .ensureAndGetPreferredCurrency();

  /// All that the data depends on
  static Object _dataKey(BalanceBarChart widget) => (
    widget.filters,
    widget.dateRange.startDate,
    widget.dateRange.endDate,
    widget.dateRange.datePeriod.periodType,
    widget.dateRange.datePeriod.periodicity,
  );

  @override
  void initState() {
    super.initState();
    _dataStream = getData();
  }

  @override
  void didUpdateWidget(covariant BalanceBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_dataKey(oldWidget) != _dataKey(widget)) _dataStream = getData();
  }

  List<PeriodBucket> _getBuckets(List<BalanceChange> changes) {
    final now = DateTime.now();
    final firstDate = changes.firstOrNull?.date ?? now;
    final isAllTime =
        widget.dateRange.datePeriod.periodType == PeriodType.allTime;

    return splitPeriod(
      widget.dateRange,
      start:
          widget.dateRange.startDate ??
          (isAllTime
              ? DateTime(max(firstDate.toLocal().year, now.year - 5))
              : firstDate.toLocal().justDay()),
      end:
          widget.dateRange.endDate ??
          (isAllTime ? DateTime(now.year + 1) : now.justDay(dayOffset: 1)),
    );
  }

  Stream<IncomeExpenseChartDataItem> getData() => Rx.combineLatest2(
    watchBalanceChanges(
      widget.filters.copyWith(
        transactionTypes: [
          TransactionType.income,
          TransactionType.expense,
        ].intersectionWithNullable(widget.filters.transactionTypes).toList(),
        minDate: widget.dateRange.startDate,
        maxDate: widget.dateRange.endDate,
      ),
    ),
    ExchangeRateService.instance.watchRates(),
    (changes, rates) {
      final buckets = _getBuckets(changes);

      double sumOf(PeriodBucket bucket, TransactionType type) {
        final balance = <String, double>{};

        for (final change in changes) {
          if (change.type == type && bucket.contains(change.date)) {
            balance.addAmount(change.currency, change.amount);
          }
        }

        return rates
            .convertAll(
              balance,
              to:
                  appStateSettings[SettingKey.preferredCurrency] ??
                  ExchangeRateTable.baseCurrency,
              source: appStateSettings[SettingKey.preferredRateSource],
            )
            .total;
      }

      return IncomeExpenseChartDataItem(
        income: [for (final b in buckets) sumOf(b, TransactionType.income)],
        expense: [for (final b in buckets) sumOf(b, TransactionType.expense)],
        shortTitles: [for (final b in buckets) b.shortTitle],
        longTitles: [for (final b in buckets) b.longTitle],
      );
    },
  );

  BorderRadius getBarRadius({required double radius, bool isNegative = false}) {
    Radius circularRadius = Radius.circular(radius);

    return BorderRadius.only(
      topLeft: isNegative ? Radius.zero : circularRadius,
      topRight: isNegative ? Radius.zero : circularRadius,
      bottomLeft: isNegative ? circularRadius : Radius.zero,
      bottomRight: isNegative ? circularRadius : Radius.zero,
    );
  }

  BarChartGroupData makeGroupData(
    int x,
    double income,
    double expense, {
    double width = 22,
    List<int> showTooltips = const [],
  }) {
    bool isTouched = touchedBarGroupIndex == x;

    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: income,
          color: isTouched
              ? AppColors.of(context).success.lighten(0.2)
              : AppColors.of(context).success,
          width: width * (isTouched ? 1.2 : 1),
          borderRadius: getBarRadius(
            radius: width / 6,
            isNegative: income.isNegative,
          ),
        ),
        BarChartRodData(
          toY: -expense,
          color: isTouched
              ? AppColors.of(context).danger.lighten(0.2)
              : AppColors.of(context).danger,
          width: width * (isTouched ? 1.2 : 1),
          borderRadius: getBarRadius(
            radius: width / 6,
            isNegative: (-expense).isNegative,
          ),
        ),
      ],
      showingTooltipIndicators: showTooltips,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: PrivateModeBuilder(
        builder: (context, isInPrivateMode) => StreamBuilder(
          stream: _currencyStream,
          builder: (context, userCurrencySnapshot) {
            return StreamBuilder(
              stream: _dataStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [CircularProgressIndicator()],
                      ),
                    ],
                  );
                }

                final ultraLightBorderColor = isAppInLightBrightness(context)
                    ? Colors.black12
                    : Colors.white12;

                final lightBorderColor = isAppInLightBrightness(context)
                    ? Colors.black26
                    : Colors.white24;

                return BarChart(
                  BarChartData(
                    maxY:
                        snapshot.data!.expense.every((ex) => ex == 0) &&
                            snapshot.data!.income.every((inc) => inc == 0)
                        ? 10.2
                        : null,
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        fitInsideVertically: true,
                        fitInsideHorizontally: true,
                        getTooltipColor: (spot) =>
                            Theme.of(context).colorScheme.surface,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          if (isInPrivateMode) return null;

                          final barRodsToY = group.barRods.map((e) => e.toY);

                          return BarTooltipItem(
                            '${snapshot.data!.longTitles[group.x]}\n',
                            const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              decoration: TextDecoration.underline,
                            ),
                            textAlign: TextAlign.start,
                            children: [
                              TextSpan(
                                text: '↑ ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.of(context).success,
                                  decoration: TextDecoration.none,
                                ),
                                children: UINumberFormatter.currency(
                                  currency: userCurrencySnapshot.data,
                                  amountToConvert: barRodsToY.elementAt(0),
                                ).getTextSpanList(context),
                              ),
                              const TextSpan(text: '\n'),
                              TextSpan(
                                text: '↓ ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.of(context).danger,
                                  decoration: TextDecoration.none,
                                ),
                                children: UINumberFormatter.currency(
                                  currency: userCurrencySnapshot.data,
                                  amountToConvert: barRodsToY.elementAt(1),
                                ).getTextSpanList(context),
                              ),
                            ],
                          );
                        },
                      ),
                      touchCallback: (event, barTouchResponse) {
                        if (!event.isInterestedForInteractions ||
                            barTouchResponse == null ||
                            barTouchResponse.spot == null) {
                          touchedBarGroupIndex = -1;
                          touchedRodDataIndex = -1;
                          return;
                        }

                        touchedBarGroupIndex =
                            barTouchResponse.spot!.touchedBarGroupIndex;

                        touchedRodDataIndex =
                            barTouchResponse.spot!.touchedRodDataIndex;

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
                            return SideTitleWidget(
                              meta: meta,
                              child: Text(
                                snapshot.data!.shortTitles[value.toInt()],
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
                        bottom: BorderSide(
                          width: 1,
                          color: ultraLightBorderColor,
                        ),
                      ),
                    ),
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) {
                        if (value != 0) {
                          return defaultGridLine(value).copyWith(
                            strokeWidth: 0.5,
                            color: ultraLightBorderColor,
                          );
                        }

                        return defaultGridLine(
                          value,
                        ).copyWith(strokeWidth: 0.75, color: lightBorderColor);
                      },
                    ),
                    barGroups: List.generate(snapshot.data!.income.length, (i) {
                      return makeGroupData(
                        i,
                        snapshot.data!.income[i],
                        snapshot.data!.expense[i],
                        width: 75 / snapshot.data!.income.length,
                      );
                    }),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
