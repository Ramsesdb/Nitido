import 'dart:math';

import 'package:flutter/material.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';

class CategoryButtonSelector extends StatelessWidget {
  const CategoryButtonSelector({
    super.key,
    required this.iconWidget,
    required this.label,
    required this.minWidth,
  });

  final IconDisplayer iconWidget;
  final String label;

  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );

    // Wider if a word needs it, so no word is split or shrunk with big text.
    // A line can end after a space, a slash or a hyphen.
    var width = minWidth;
    for (final word in label.split(RegExp(r'\s+|(?<=[/-])'))) {
      painter.text = TextSpan(text: word, style: style);
      painter.layout();
      width = max(width, painter.width.ceilToDouble());
    }
    painter.dispose();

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
            style: style,
          ),
        ),
      ],
    );
  }
}
