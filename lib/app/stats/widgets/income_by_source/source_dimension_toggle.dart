import 'package:flutter/material.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Dimension for breaking down income data
enum BreakdownDimension { tag, category }

/// A Material 3 SegmentedButton that toggles between tags and categories.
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

    return SegmentedButton<BreakdownDimension>(
      segments: [
        ButtonSegment(
          value: BreakdownDimension.tag,
          label: Text(t.stats.by_tags),
          icon: const Icon(Icons.label_rounded),
        ),
        ButtonSegment(
          value: BreakdownDimension.category,
          label: Text(t.stats.by_categories),
          icon: const Icon(Icons.category_rounded),
        ),
      ],
      showSelectedIcon: false,
      selected: {value},
      onSelectionChanged: (newSelection) {
        onChanged(newSelection.first);
      },
    );
  }
}
