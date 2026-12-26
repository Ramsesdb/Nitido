import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

AxisTitles get noAxisTitles =>
    const AxisTitles(sideTitles: SideTitles(showTitles: false));

TextStyle smallAxisTitleStyle(BuildContext context) =>
    Theme.of(context).textTheme.labelSmall!.copyWith(fontSize: 10);

/// The room for axis titles that need [size] with the default text size. It
/// grows with the texts, so that they are not split or cut.
double axisTitlesSize(BuildContext context, double size) =>
    MediaQuery.textScalerOf(context).scale(10) / 10 * size;
