import 'package:flutter/material.dart';

/// One of the options of [ChoicePills].
class ChoicePill<T> {
  const ChoicePill(this.value, this.label, {this.icon});

  final T value;
  final String label;

  /// Shown instead of the [label], which the screen readers still read.
  final IconData? icon;
}

/// A short row of options with one of them selected, like the periods of a
/// chart or the market of a rate.
class ChoicePills<T> extends StatelessWidget {
  const ChoicePills({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.framed = false,
  });

  final List<ChoicePill<T>> options;

  /// The selected value, if it is one of the [options].
  final T? selected;

  final ValueChanged<T> onSelected;

  /// Inside a bordered track, like a segmented button.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final pills = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: framed ? 0 : 4,
      children: [for (final option in options) _pill(context, option)],
    );

    // Smaller when there is no space, and never cut
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: framed
          ? Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: pills,
            )
          : pills,
    );
  }

  Widget _pill(BuildContext context, ChoicePill<T> option) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = option.value == selected;
    final color = isSelected ? colors.primary : colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected
            ? colors.primary.withValues(alpha: 0.16)
            : Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelected(option.value),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 44,
              minHeight: framed ? 32 : 40,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: option.icon != null
                    ? Icon(
                        option.icon,
                        size: 18,
                        color: color,
                        semanticLabel: option.label,
                      )
                    : Text(
                        option.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
