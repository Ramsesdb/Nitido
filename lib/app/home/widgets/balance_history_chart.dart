import 'package:collection/collection.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/ui_number_formatter.dart';
import 'package:nitido/core/presentation/widgets/private_mode_builder.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The balance along a period, from side to side and without axes. Touch it to
/// see the money of each day, except in the private mode.
class BalanceHistoryChart extends StatelessWidget {
  const BalanceHistoryChart({
    super.key,
    required this.values,
    required this.dates,
    required this.currency,
    this.height = defaultHeight,
  });

  static const double defaultHeight = 116;

  final List<double> values;

  /// The moment of each value. Each one has the money before it, and null is
  /// now.
  final List<DateTime?> dates;

  final CurrencyInDB? currency;

  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final lowest = values.min;
    final highest = values.max;
    var below = (highest - lowest) * 0.3;
    var above = (highest - lowest) * 0.1;
    // A flat line in the middle. Otherwise the lowest day is not on the floor.
    if (below == 0) below = above = highest == 0 ? 1 : highest.abs() * 0.2;

    return Semantics(
      label: Translations.of(context).home.balance_history,
      child: SizedBox(
        height: height,
        child: RepaintBoundary(
          child: PrivateModeBuilder(
            builder: (context, isInPrivateMode) => LineChart(
              LineChartData(
                minX: 0,
                maxX: values.length - 1,
                minY: lowest - below,
                maxY: highest + above,
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineTouchData: LineTouchData(
                  enabled: !isInPrivateMode,
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideVertically: true,
                    fitInsideHorizontally: true,
                    getTooltipColor: (_) => colors.surfaceContainerHighest,
                    getTooltipItems: (spots) => [
                      for (final spot in spots)
                        _tooltip(context, spot.x.toInt()),
                    ],
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      for (final (index, value) in values.indexed)
                        FlSpot(index.toDouble(), value),
                    ],
                    isCurved: true,
                    curveSmoothness: 0.15,
                    preventCurveOverShooting: true,
                    color: colors.primary,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          colors.primary.withValues(alpha: 0.28),
                          colors.primary.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  LineTooltipItem _tooltip(BuildContext context, int index) {
    final colors = Theme.of(context).colorScheme;
    // The money before a midnight is the one of the day before
    final day =
        dates[index]?.subtract(const Duration(milliseconds: 1)) ??
        DateTime.now();

    return LineTooltipItem(
      '${DateFormat.yMMMd().format(day)}\n',
      TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
      children: UINumberFormatter.currency(
        currency: currency,
        amountToConvert: values[index],
        integerStyle: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          color: colors.onSurface,
        ),
      ).getTextSpanList(context),
    );
  }
}
