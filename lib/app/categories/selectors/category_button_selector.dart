import 'dart:math';

import 'package:flutter/material.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';

class CategoryButtonSelector extends StatelessWidget {
  const CategoryButtonSelector({
    super.key,
    required this.iconWidget,
    required this.label,
    required this.width,
  });

  final IconDisplayer iconWidget;
  final String label;

  final double width;

  static TextStyle? _labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelSmall;

  /// The width that [label] needs so that none of its words is split. A line
  /// can end after a space, a slash or a hyphen.
  static double widthFor(BuildContext context, String label) {
    var style = DefaultTextStyle.of(context).style.merge(_labelStyle(context));
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }

    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );

    var width = 0.0;
    for (final word in label.split(RegExp(r'\s+|(?<=[/-])'))) {
      painter.text = TextSpan(text: word, style: style);
      painter.layout();
      width = max(width, painter.width.ceilToDouble());
    }
    painter.dispose();

    return width;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        iconWidget,
        const SizedBox(height: 4),
        SizedBox(
          width: width,
          child: Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: _labelStyle(context),
          ),
        ),
      ],
    );
  }
}
