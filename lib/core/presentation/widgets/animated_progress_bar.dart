import 'package:flutter/material.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/presentation/animations/fade_in.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/ui_number_formatter.dart';

class AnimatedProgressBar extends StatefulWidget {
  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.radius = 2,
    this.color,
    this.animationDuration = 750,
    this.width = 8,
    this.direction = Axis.horizontal,
    this.showPercentageText = false,
  }) /* :  assert(value <= 1 && value >= 0) */;

  /// Percentage of the bar to occupy. Must be a value between 0 and 1. While it
  /// is null, as not known yet, the bar is empty and without percentage.
  final double? value;

  final double radius;

  /// Width of the bar
  final double width;

  final Axis direction;

  /// Color of the progress bar. Will be the primary color of the app if null
  final Color? color;

  /// Animation duration in milliseconds
  final int animationDuration;

  final bool showPercentageText;

  /// [width], or what the percentage inside needs with a bigger text.
  double thickness(BuildContext context) => showPercentageText
      ? MediaQuery.textScalerOf(context).scale(width)
      : width;

  @override
  State<AnimatedProgressBar> createState() => _AnimatedProgressBarState();
}

class _AnimatedProgressBarState extends State<AnimatedProgressBar> {
  bool get isHorizontal => widget.direction == Axis.horizontal;
  bool get isVertical => widget.direction == Axis.vertical;

  @override
  Widget build(BuildContext context) {
    var barRadius = BorderRadius.circular(widget.radius);

    final barColor = widget.color ?? Theme.of(context).colorScheme.primary;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: widget.animationDuration),
      curve: Curves.easeInOutCubic,
      tween: Tween<double>(begin: 0, end: widget.value ?? 0),
      builder: (context, value, child) {
        if (value.isNaN) value = 0;

        final bar = ClipRRect(
          borderRadius: barRadius,
          child: Container(
            height: isHorizontal ? widget.thickness(context) : double.infinity,
            width: isHorizontal ? double.infinity : widget.thickness(context),
            decoration: BoxDecoration(color: barColor.withValues(alpha: 0.12)),
            child: FractionallySizedBox(
              widthFactor: isHorizontal ? value : 1,
              heightFactor: isHorizontal ? 1 : value,
              alignment: isHorizontal
                  ? FractionalOffset.centerLeft
                  : FractionalOffset.bottomCenter,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: barRadius,
                  color: barColor,
                ),
              ),
            ),
          ),
        );

        if (!widget.showPercentageText || widget.value == null) {
          return bar;
        }

        return Stack(
          children: [
            bar,
            Positioned.fill(child: _percentage(context, barColor, value)),
          ],
        );
      },
    );
  }

  /// The percentage in two colors, split by the shape of the fill ([filled],
  /// from 0 to 1), so it can be read even when the end of the bar crosses it.
  Widget _percentage(BuildContext context, Color barColor, double filled) {
    final isDarkMode = isAppInDarkBrightness(context);

    Widget label(Color color, {required bool onFill}) => ClipPath(
      clipper: _FillClipper(
        filled: filled.clamp(0.0, 1.0),
        radius: widget.radius,
        direction: widget.direction,
        onFill: onFill,
      ),
      child: Align(
        alignment: Alignment.center,
        child: RotatedBox(
          quarterTurns: isVertical ? 1 : 0,
          child: UINumberFormatter.percentage(
            amountToConvert: widget.value!,
            showDecimals: false,
            integerStyle: Theme.of(context).textTheme.labelMedium!.copyWith(
              color: color,
              fontSize: widget.width * (widget.width > 20 ? 0.6 : 0.75),
            ),
          ).getTextWidget(context),
        ),
      ),
    );

    return FadeIn(
      duration: Duration(
        milliseconds: (widget.animationDuration * 0.75).round(),
      ),
      delay: Duration(milliseconds: (widget.animationDuration * 0.25).round()),
      child: Stack(
        fit: StackFit.expand,
        children: [
          label(
            barColor.lightenPastel(amount: isDarkMode ? 0.6 : -0.6),
            onFill: false,
          ),
          // Only one of the two copies of the text is read aloud
          ExcludeSemantics(
            child: label(
              barColor.darkenPastel(amount: isDarkMode ? 0.8 : -0.9),
              onFill: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// The filled part of the bar, or the rest of it.
class _FillClipper extends CustomClipper<Path> {
  const _FillClipper({
    required this.filled,
    required this.radius,
    required this.direction,
    required this.onFill,
  });

  final double filled;
  final double radius;
  final Axis direction;
  final bool onFill;

  @override
  Path getClip(Size size) {
    final fill = direction == Axis.horizontal
        ? Rect.fromLTWH(0, 0, size.width * filled, size.height)
        : Rect.fromLTRB(0, size.height * (1 - filled), size.width, size.height);
    final shape = Path()
      ..addRRect(RRect.fromRectAndRadius(fill, Radius.circular(radius)));

    if (onFill) return shape;

    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      shape,
    );
  }

  @override
  bool shouldReclip(_FillClipper oldClipper) =>
      oldClipper.filled != filled ||
      oldClipper.radius != radius ||
      oldClipper.direction != direction ||
      oldClipper.onFill != onFill;
}

class IndicatorLabelOptions {
  /// The label text widget to show. If null, no label will be shown
  final Widget? label;

  /// A percentage (0 to 1) indicating where to position the label along the bar
  final double labelPercent;

  /// The color of the indicator line and label background
  final Color? indicatorColor;

  /// Whether to show the label before (above/left) the bar instead of after (below/right)
  final bool isLabelBeforeBar;

  IndicatorLabelOptions({
    required this.label,
    required this.labelPercent,
    this.indicatorColor,
    this.isLabelBeforeBar = false,
  });
}

class AnimatedProgressBarWithIndicatorLabel extends StatelessWidget {
  AnimatedProgressBarWithIndicatorLabel({
    super.key,
    required this.animatedProgressBar,
    required this.indicatorLabelOptions,

    this.enableLabel = true,
  }) : assert(
         animatedProgressBar.direction == Axis.horizontal,
         'AnimatedProgressBarWithIndicatorLabel only supports horizontal AnimatedProgressBar by the moment',
       );

  final AnimatedProgressBar animatedProgressBar;
  final IndicatorLabelOptions indicatorLabelOptions;
  final bool enableLabel;

  @override
  Widget build(BuildContext context) {
    if (!enableLabel) {
      return animatedProgressBar;
    }

    final barWidth = animatedProgressBar.thickness(context);
    final labelColor =
        indicatorLabelOptions.indicatorColor ??
        Theme.of(context).colorScheme.tertiary;

    const indicatorLabelOffset = 5;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            animatedProgressBar,
            Positioned(
              left: constraints.maxWidth * indicatorLabelOptions.labelPercent,
              child: FadeIn(
                duration: Duration(
                  milliseconds: (animatedProgressBar.animationDuration * 0.5)
                      .round(),
                ),
                delay: Duration(
                  milliseconds: (animatedProgressBar.animationDuration * 0.5)
                      .round(),
                ),
                child: Stack(
                  children: [
                    // ----- INDICATOR LABEL ----- //
                    if (indicatorLabelOptions.label != null)
                      Transform.translate(
                        offset: Offset(
                          0,
                          indicatorLabelOptions.isLabelBeforeBar
                              ? -1.0 * indicatorLabelOffset + 1
                              : barWidth + indicatorLabelOffset - 1,
                        ),
                        child: FractionalTranslation(
                          translation: Offset(
                            indicatorLabelOptions.labelPercent < 0.1
                                ? -0.1
                                : indicatorLabelOptions.labelPercent > 0.9
                                ? -0.8
                                : -0.5,
                            indicatorLabelOptions.isLabelBeforeBar ? -1 : 0,
                          ),
                          child: DefaultTextStyle(
                            style: Theme.of(context).textTheme.labelSmall!
                                .copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onTertiary,
                                ),
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            child: Container(
                              decoration: BoxDecoration(
                                color: labelColor,
                                borderRadius: BorderRadius.circular(2),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: indicatorLabelOptions.label,
                            ),
                          ),
                        ),
                      ),

                    // ----- INDICATOR LINE POINTER ----- //
                    Transform.translate(
                      offset: Offset(0, -1.0 * indicatorLabelOffset),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          width: 2.5,
                          height: barWidth + indicatorLabelOffset * 2,
                          color: labelColor.withValues(alpha: 0.75),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
