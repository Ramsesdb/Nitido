import 'package:flutter/material.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';

class CategoryButtonSelector extends StatelessWidget {
  const CategoryButtonSelector({
    super.key,
    required this.iconWidget,
    required this.label,
    required this.maxTextSize,
  });

  final IconDisplayer iconWidget;
  final String label;

  final double maxTextSize;

  @override
  Widget build(BuildContext context) {
    // A single word gets smaller instead of being broken in two lines
    final isOneWord = !label.trim().contains(' ');
    final text = Text(
      label,
      maxLines: isOneWord ? 1 : 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelSmall,
    );

    return Column(
      children: [
        iconWidget,
        const SizedBox(height: 4),
        SizedBox(
          width: maxTextSize,
          child: isOneWord
              ? FittedBox(fit: BoxFit.scaleDown, child: text)
              : text,
        ),
      ],
    );
  }
}
