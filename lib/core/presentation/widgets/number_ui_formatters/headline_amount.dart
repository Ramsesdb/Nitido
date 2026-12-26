import 'package:flutter/material.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';

/// The main amount of a card or of a header, like the balance of the home page:
/// big and bold, with a smaller grey symbol and decimals. It gets smaller
/// instead of being cut.
class HeadlineAmount extends StatelessWidget {
  const HeadlineAmount({
    super.key,
    required this.amount,
    this.currency,
    this.size = 28,
    this.color,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final double amount;

  /// The preferred currency by default
  final CurrencyInDB? currency;

  final double size;
  final Color? color;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final smaller = TextStyle(
      fontSize: size * 0.68,
      fontWeight: FontWeight.w700,
      color: color ?? colors.onSurfaceVariant,
    );

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: CurrencyDisplayer(
        amountToConvert: amount,
        currency: currency,
        integerStyle: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w700,
          color: color ?? colors.onSurface,
        ),
        decimalsStyle: smaller,
        currencyStyle: smaller,
      ),
    );
  }
}
