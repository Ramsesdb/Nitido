import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/widgets/choice_pills.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Dimension for breaking down income data
enum BreakdownDimension { tag, category }

/// Toggles the breakdown between tags and categories.
class SourceDimensionToggle extends StatelessWidget {
  const SourceDimensionToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final BreakdownDimension value;
  final ValueChanged<BreakdownDimension> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return ChoicePills<BreakdownDimension>(
      framed: true,
      options: [
        ChoicePill(BreakdownDimension.tag, t.stats.by_tags),
        ChoicePill(BreakdownDimension.category, t.stats.by_categories),
      ],
      selected: value,
      onSelected: onChanged,
    );
  }
}
