import 'package:collection/collection.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/stats/widgets/income_by_source/income_source.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/ui_number_formatter.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Pie chart showing total income breakdown by tag or category for the entire
/// date range (no temporal granularity). Follows the same pattern as
/// `pie_chart_by_categories.dart`.
class IncomePieChart extends StatefulWidget {
  const IncomePieChart({super.key, required this.sources});

  /// Null while loading
  final List<IncomeSource>? sources;

  @override
  State<IncomePieChart> createState() => _IncomePieChartState();
}

class _IncomePieChartState extends State<IncomePieChart> {
  int touchedIndex = -1;
  static const double _centerRadius = 35;

  List<PieChartSectionData> _buildSections(List<IncomeSource> data) {
    if (data.isEmpty) {
      return [
        PieChartSectionData(
          color: Colors.grey.withValues(alpha: 0.175),
          value: 100,
          radius: 50,
          showTitle: false,
        ),
      ];
    }

    final total = data.map((e) => e.value).sum;
    double totalPercentAccumulated = 0;

    return data.mapIndexed((index, element) {
      final isTouched = index == touchedIndex;
      final radius = isTouched ? 60.0 : 50.0;
      final percentage = element.value / total;
      totalPercentAccumulated += percentage;

      final showBadge = percentage > 0.05;

      return PieChartSectionData(
        color: element.color,
        value: percentage,
        title: '',
        radius: radius,
        titlePositionPercentageOffset: 1.4,
        badgePositionPercentageOffset: .98,
        badgeWidget: !showBadge
            ? null
            : Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: isTouched ? 1 : 0,
                    child: Center(
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          totalPercentAccumulated - percentage / 2 < 0.5
                              ? -34
                              : 34,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: element.color,
                              width: 1.5,
                            ),
                            color: Theme.of(context).canvasColor,
                          ),
                          child: UINumberFormatter.percentage(
                            amountToConvert: percentage,
                            showDecimals: false,
                            integerStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ).getTextWidget(context),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).canvasColor,
                      border: Border.all(width: 2, color: element.color),
                    ),
                    padding: const EdgeInsets.all(6),
                    child: Icon(Icons.circle, size: 12, color: element.color),
                  ),
                ],
              ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final sources = widget.sources;

    if (sources == null) return const LinearProgressIndicator();

    final data = sources.where((source) => source.value > 0).toList();

    return SizedBox(
      height: 260,
      child: Stack(
        children: [
          RepaintBoundary(
            child: PieChart(
              curve: Curves.easeOut,
              duration: const Duration(milliseconds: 250),
              PieChartData(
                startDegreeOffset: -45,
                pieTouchData: PieTouchData(
                  touchCallback: (FlTouchEvent event, pieTouchResponse) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          pieTouchResponse == null ||
                          pieTouchResponse.touchedSection == null) {
                        touchedIndex = -1;
                        return;
                      }
                      touchedIndex =
                          pieTouchResponse.touchedSection!.touchedSectionIndex;
                    });
                  },
                ),
                borderData: FlBorderData(show: false),
                sectionsSpace: 0,
                centerSpaceRadius: _centerRadius,
                sections: _buildSections(data),
              ),
            ),
          ),
          Positioned.fill(
            child: Align(
              alignment: Alignment.center,
              child: Container(
                width: _centerRadius * 2.25,
                height: _centerRadius * 2.25,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(
                    context,
                  ).colorScheme.surface.withValues(alpha: 0.1),
                ),
              ),
            ),
          ),
          if (data.isEmpty)
            Positioned.fill(
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  Translations.of(context).general.insufficient_data,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
