import 'package:flutter/material.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/ui_number_formatter.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../app_colors.dart';

/// How something has changed: an arrow with the amount and/or the percentage,
/// and what it is compared with.
///
/// A change that can not be known, like a percentage of nothing, is not shown.
class TrendingValue extends StatelessWidget {
  const TrendingValue({
    super.key,
    this.percentage,
    this.value,
    this.valueCurrency,
    this.afterText,
    this.inverse = false,
    this.showPercentageDecimals = true,
    this.fontSize = 13,
    this.fontWeight = FontWeight.w700,
    this.filled = true,
  });

  /// As a fraction: `0.12` is 12%. The sign is told by the arrow.
  final double? percentage;

  /// The money that has changed, in [valueCurrency]. It is hidden in the
  /// private mode.
  final double? value;
  final CurrencyInDB? valueCurrency;

  /// What it is compared with, like "vs prev.".
  final String? afterText;

  /// Whether going up is bad, like for the expenses.
  final bool inverse;

  final bool showPercentageDecimals;
  final double fontSize;
  final FontWeight fontWeight;

  /// Whether it is painted in a pill of its color.
  final bool filled;

  bool get _hasPercentage => percentage != null && percentage!.isFinite;

  /// 1 when it goes up, -1 when it goes down, and 0 when it does not change
  /// enough to be seen.
  int get _direction {
    final value = this.value;
    if (value != null && value.abs() >= 0.005) return value.sign.toInt();

    if (!_hasPercentage) return 0;

    final smallestShown = showPercentageDecimals ? 0.00005 : 0.005;
    return percentage!.abs() < smallestShown ? 0 : percentage!.sign.toInt();
  }

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    if (value == null && !_hasPercentage) return const SizedBox.shrink();

    final t = Translations.of(context).general;
    final direction = _direction;
    final meaning = inverse ? -direction : direction;
    final colors = AppColors.of(context);
    final neutral = Theme.of(context).colorScheme.onSurfaceVariant;
    // Of the texts, and of the pill behind them
    final (color, tint) = meaning == 0
        ? (neutral, neutral)
        : meaning > 0
        ? (colors.successText, colors.success)
        : (colors.dangerText, colors.danger);
    final style = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          direction > 0
              ? Icons.arrow_drop_up_rounded
              : direction < 0
              ? Icons.arrow_drop_down_rounded
              : Icons.remove_rounded,
          size: fontSize * 1.5,
          color: color,
          semanticLabel: direction > 0
              ? t.trend_up
              : direction < 0
              ? t.trend_down
              : t.trend_flat,
        ),
        if (value != null)
          CurrencyDisplayer(
            amountToConvert: value.abs(),
            currency: valueCurrency,
            // Cents only for small changes
            showDecimals: value.abs() < 100,
            integerStyle: style,
            decimalsStyle: style,
          ),
        if (value != null && _hasPercentage) Text(' · ', style: style),
        if (_hasPercentage)
          UINumberFormatter.percentage(
            amountToConvert: percentage!.abs(),
            showDecimals: showPercentageDecimals,
            integerStyle: style,
            decimalsStyle: style,
          ).getTextWidget(context),
        if (afterText != null)
          Text(
            ' $afterText',
            style: style.copyWith(
              fontSize: fontSize * 0.9,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );

    // Smaller when there is no space, and never cut
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: filled
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 3, 10, 3),
                child: content,
              ),
            )
          : content,
    );
  }
}
