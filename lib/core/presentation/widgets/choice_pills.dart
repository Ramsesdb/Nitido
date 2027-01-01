import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/button_size.dart';

/// One of the options of [ChoicePills].
class ChoicePill<T> {
  const ChoicePill(this.value, this.label, {this.icon, this.trailingIcon});

  final T value;
  final String label;

  /// Shown instead of the [label], which the screen readers still read.
  final IconData? icon;

  /// After the [label].
  final IconData? trailingIcon;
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
    this.size = ButtonSize.normal,
  });

  final List<ChoicePill<T>> options;

  /// The selected value, if it is one of the [options].
  final T? selected;

  final ValueChanged<T> onSelected;

  /// Inside a bordered track, like a segmented button.
  final bool framed;

  final ButtonSize size;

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
    final (height, minWidth, padding, fontSize) = switch (size) {
      ButtonSize.small => (framed ? 26.0 : 32.0, 36.0, 8.0, 11.0),
      ButtonSize.normal => (framed ? 32.0 : 40.0, 44.0, 10.0, 13.0),
      ButtonSize.large => (framed ? 42.0 : 48.0, 54.0, 14.0, 16.0),
    };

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
            constraints: BoxConstraints(minWidth: minWidth, minHeight: height),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: option.icon != null
                    ? Icon(
                        option.icon,
                        size: fontSize + 5,
                        color: color,
                        semanticLabel: option.label,
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 4,
                        children: [
                          Text(
                            option.label,
                            style: TextStyle(
                              fontSize: fontSize,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                          if (option.trailingIcon case final icon?)
                            Icon(icon, size: fontSize + 3, color: color),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
