import 'package:collection/collection.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/stats/utils/common_axis_titles.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_evolution.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/extensions/lists.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/date-utils/date_range_buckets.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/headline_amount.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/ui_number_formatter.dart';
import 'package:nitido/core/presentation/widgets/private_mode_builder.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/presentation/widgets/trending_value.dart';
import 'package:nitido/core/utils/constants.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';
import 'package:skeletonizer/skeletonizer.dart';

class LineChartDataItem {
  List<double> balance;
  List<String> labels;

  LineChartDataItem({required this.balance, required this.labels});
}

class FundEvolutionInfo extends StatelessWidget {
  const FundEvolutionInfo({
    super.key,
    this.filters = const TransactionFilterSet(),
    required this.dateRange,
    this.showBalanceHeader = false,
  });

  final DatePeriodState dateRange;

  final bool showBalanceHeader;

  final TransactionFilterSet filters;

  @override
  Widget build(BuildContext context) {
    final accountService = AccountService.instance;

    final t = Translations.of(context);

    return StreamBuilder(
      stream: filters.accounts(),
      builder: (context, accountsSnapshot) {
        return Column(
          children: [
            if (showBalanceHeader)
              Builder(
                builder: (context) {
                  final accounts = accountsSnapshot.data;

                  final labelStyle = TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  );

                  // The comparison goes below the balance when they do not fit
                  return Skeletonizer(
                    enabled: accounts == null,
                    child: SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.end,
                        spacing: 16,
                        runSpacing: 8,
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.stats.final_balance, style: labelStyle),
                              if (accounts == null)
                                Text(
                                  '--',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall,
                                ),
                              if (accounts != null)
                                StreamBuilder(
                                  stream:
                                      Rx.combineLatest2<
                                        double,
                                        double,
                                        ({double converted, double native})
                                      >(
                                        accountService.getAccountsMoney(
                                          accountIds: accounts.map((e) => e.id),
                                          trFilters: filters,
                                          date: dateRange.endDate,
                                        ),
                                        accountService.getAccountsMoney(
                                          accountIds: accounts.map((e) => e.id),
                                          trFilters: filters,
                                          date: dateRange.endDate,
                                          convertToPreferredCurrency: false,
                                        ),
                                        (converted, native) => (
                                          converted: converted,
                                          native: native,
                                        ),
                                      ),
                                  builder: (context, snapshot) {
                                    if (!snapshot.hasData) {
                                      return const Bone(width: 70, height: 40);
                                    }

                                    final preferredCurrency =
                                        appStateSettings[SettingKey
                                            .preferredCurrency] ??
                                        'USD';
                                    final selectedCurrencies = accounts
                                        .map((e) => e.currencyId)
                                        .toSet();

                                    final singleNativeCurrencyCode =
                                        selectedCurrencies.length == 1
                                        ? selectedCurrencies.first
                                        : null;

                                    final showNativeFallback =
                                        singleNativeCurrencyCode != null &&
                                        singleNativeCurrencyCode !=
                                            preferredCurrency &&
                                        snapshot.data!.converted == 0 &&
                                        snapshot.data!.native != 0;

                                    final fallbackCurrency = showNativeFallback
                                        ? accounts.first.currency
                                        : null;

                                    return HeadlineAmount(
                                      amount: showNativeFallback
                                          ? snapshot.data!.native
                                          : snapshot.data!.converted,
                                      currency: fallbackCurrency,
                                    );
                                  },
                                ),
                            ],
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                t.stats.compared_to_previous_period,
                                style: labelStyle,
                              ),
                              if (accounts != null)
                                StreamBuilder(
                                  stream: accountService
                                      .getAccountsMoneyVariation(
                                        accounts: accounts,
                                        startDate: dateRange.startDate,
                                        endDate: dateRange.endDate,
                                        trFilters: filters,
                                        convertToPreferredCurrency: true,
                                      ),
                                  builder: (context, snapshot) {
                                    if (!snapshot.hasData) {
                                      return const Bone(width: 52, height: 22);
                                    }

                                    return TrendingValue(
                                      percentage: snapshot.data,
                                      filled: false,
                                      fontSize: 20,
                                    );
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),
            SizedBox(
              height: 260,
              child: Builder(
                builder: (context) {
                  const loadingWidget = Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [CircularProgressIndicator()],
                      ),
                    ],
                  );

                  if (!accountsSnapshot.hasData) {
                    return loadingWidget;
                  }

                  return FundEvolutionLineChart(
                    accounts: accountsSnapshot.data!,
                    filters: filters,
                    loadingWidget: loadingWidget,
                    startDate: dateRange.startDate,
                    endDate: dateRange.endDate,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class FundEvolutionLineChart extends StatefulWidget {
  const FundEvolutionLineChart({
    super.key,
    required this.accounts,
    this.startDate,
    this.endDate,
    required this.filters,
    required this.loadingWidget,
  });

  /// Accounts whose money is in the chart
  final List<Account> accounts;

  /// The opening of the first account by default
  final DateTime? startDate;

  /// The current moment by default
  final DateTime? endDate;

  final TransactionFilterSet filters;
  final Widget loadingWidget;

  @override
  State<FundEvolutionLineChart> createState() => _FundEvolutionLineChartState();
}

class _FundEvolutionLineChartState extends State<FundEvolutionLineChart> {
  late Stream<LineChartDataItem?> _dataStream;

  final _currencyStream = CurrencyService.instance
      .ensureAndGetPreferredCurrency();

  @override
  void initState() {
    super.initState();
    _dataStream = getEvolutionData();
  }

  @override
  void didUpdateWidget(covariant FundEvolutionLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!const ListEquality<Account>().equals(
          oldWidget.accounts,
          widget.accounts,
        ) ||
        oldWidget.startDate != widget.startDate ||
        oldWidget.endDate != widget.endDate ||
        oldWidget.filters != widget.filters) {
      _dataStream = getEvolutionData();
    }
  }

  Stream<LineChartDataItem?> getEvolutionData() {
    if (widget.accounts.isEmpty) return Stream.value(null);

    final days = evolutionDates(
      widget.startDate ?? widget.accounts.map((e) => e.date).min,
      widget.endDate ?? DateTime.now(),
    )..removeLast();

    final labels = [
      for (final day in days)
        day.year == currentYear
            ? DateFormat.MMMMd().format(day)
            : DateFormat.yMMMd().format(day),
      t.stats.final_balance,
    ];

    return watchBalanceEvolution(
      accounts: widget.accounts,
      // The last point is the balance of the header
      dates: [...days, widget.endDate],
      filters: widget.filters,
    ).map((balance) => LineChartDataItem(balance: balance, labels: labels));
  }

  @override
  Widget build(BuildContext context) {
    final lineColor = Theme.of(context).colorScheme.primary;

    return StreamBuilder(
      stream: _dataStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return widget.loadingWidget;
        }

        final ultraLightBorderColor = isAppInLightBrightness(context)
            ? Colors.black12
            : Colors.white12;

        return PrivateModeBuilder(
          builder: (context, isInPrivateMode) => StreamBuilder(
            stream: _currencyStream,
            builder: (context, userCurrencySnapshot) {
              return Stack(
                children: [
                  RepaintBoundary(
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) =>
                              defaultGridLine(value).copyWith(
                                color: ultraLightBorderColor,
                                strokeWidth: 0.5,
                              ),
                        ),
                        lineTouchData: LineTouchData(
                          enabled: snapshot.hasData,
                          touchTooltipData: LineTouchTooltipData(
                            fitInsideVertically: true,
                            fitInsideHorizontally: true,
                            getTooltipColor: (spot) =>
                                Theme.of(context).colorScheme.surface,
                            getTooltipItems: (touchedSpots) {
                              return touchedSpots.map((barSpot) {
                                final flSpot = barSpot;
                                if (isInPrivateMode) return null;

                                return LineTooltipItem(
                                  '${snapshot.data!.labels[flSpot.x.toInt()]} \n',
                                  const TextStyle(fontSize: 12),
                                  textAlign: TextAlign.start,
                                  children: UINumberFormatter.currency(
                                    currency: userCurrencySnapshot.data,
                                    amountToConvert: snapshot
                                        .data!
                                        .balance[flSpot.x.toInt()],
                                    integerStyle: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ).getTextSpanList(context),
                                );
                              }).toList();
                            },
                          ),
                        ),
                        minY: snapshot.hasData
                            ? (snapshot.data!.balance.allItemsEqual()
                                  ? snapshot.data!.balance.first - 10.2
                                  : null)
                            : 2,
                        maxY: snapshot.hasData
                            ? (snapshot.data!.balance.allItemsEqual()
                                  ? snapshot.data!.balance.first + 10.2
                                  : null)
                            : 5,
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: noAxisTitles,
                          topTitles: noAxisTitles,
                          bottomTitles: noAxisTitles,
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: snapshot.hasData,
                              reservedSize: axisTitlesSize(context, 28),
                              getTitlesWidget: (value, meta) {
                                if (value == meta.max || value == meta.min) {
                                  return Container();
                                }

                                return SideTitleWidget(
                                  meta: meta,
                                  child: BlurBasedOnPrivateMode(
                                    child: Text(
                                      meta.formattedValue,
                                      maxLines: 1,
                                      textAlign: TextAlign.end,
                                      softWrap: false,
                                      overflow: TextOverflow.visible,
                                      style: smallAxisTitleStyle(context),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: false,
                          border: Border(
                            bottom: BorderSide(color: ultraLightBorderColor),
                            right: BorderSide(color: ultraLightBorderColor),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: snapshot.hasData
                                ? List.generate(
                                    snapshot.data!.balance.length,
                                    (index) => FlSpot(
                                      index.toDouble(),
                                      snapshot.data!.balance[index],
                                    ),
                                  )
                                : [
                                    const FlSpot(0, 3),
                                    const FlSpot(2.6, 2.2),
                                    const FlSpot(4.9, 4.3),
                                    const FlSpot(6.8, 3.1),
                                    const FlSpot(8, 4),
                                    const FlSpot(9.5, 3),
                                    const FlSpot(11, 4),
                                  ],
                            isCurved: true,
                            preventCurveOverShooting: true,
                            curveSmoothness: snapshot.hasData ? 0.025 : 0.2,
                            color: snapshot.hasData
                                ? lineColor
                                : Colors.grey.withValues(alpha: 0.2),
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              applyCutOffY: true,
                              cutOffY: 0,
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: snapshot.hasData
                                    ? [
                                        lineColor.withAlpha(100),
                                        lineColor.withAlpha(1),
                                      ]
                                    : [Colors.grey, Colors.grey.lighten(0.3)]
                                          .map(
                                            (color) =>
                                                color.withValues(alpha: 0.15),
                                          )
                                          .toList(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!snapshot.hasData)
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          t.general.insufficient_data,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
