import 'package:flutter/material.dart';
import 'package:nitido/app/currencies/currency_manager.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// A total that comes from [ExchangeRateTable.convertAll].
typedef ConvertedAmount = ({double total, Set<String> missingCurrencies});

/// Displays a total with the symbol of the currency that it was converted to,
/// and warns when some money is not part of it because its rate is unknown.
///
/// It gets smaller when there is no space: a cut amount could be taken for
/// another one.
class ConvertedAmountText extends StatefulWidget {
  const ConvertedAmountText({
    super.key,
    required this.amount,
    required this.currencyCode,
    required this.integerStyle,
    this.currencyStyle,
    this.decimalsStyle,
    this.prefix,
    this.compactView = false,
    this.showDecimals = true,
  });

  final ConvertedAmount amount;
  final String currencyCode;

  final TextStyle integerStyle;
  final TextStyle? currencyStyle;
  final TextStyle? decimalsStyle;

  /// Text before the amount, with the [integerStyle].
  final String? prefix;

  final bool compactView;
  final bool showDecimals;

  @override
  State<ConvertedAmountText> createState() => _ConvertedAmountTextState();
}

class _ConvertedAmountTextState extends State<ConvertedAmountText> {
  late Stream<CurrencyInDB?> _currency = _getCurrency();

  Stream<CurrencyInDB?> _getCurrency() =>
      CurrencyService.instance.getCurrencyByCode(widget.currencyCode);

  @override
  void didUpdateWidget(ConvertedAmountText oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.currencyCode != widget.currencyCode) {
      _currency = _getCurrency();
    }
  }

  @override
  Widget build(BuildContext context) {
    final missingCurrencies = widget.amount.missingCurrencies;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.prefix case final prefix?)
                  Text(prefix, style: widget.integerStyle),
                StreamBuilder(
                  stream: _currency,
                  builder: (context, snapshot) {
                    final currency = snapshot.data;

                    // While it loads, or if the user has deleted the currency
                    final isKnown = currency?.code == widget.currencyCode;

                    return CurrencyDisplayer(
                      amountToConvert: widget.amount.total,
                      currency: isKnown
                          ? currency
                          : CurrencyInDB(
                              code: widget.currencyCode,
                              symbol: '${widget.currencyCode} ',
                              name: widget.currencyCode,
                              decimalPlaces: 2,
                              isDefault: false,
                              type: 0,
                            ),
                      compactView: widget.compactView,
                      showDecimals: widget.showDecimals,
                      integerStyle: widget.integerStyle,
                      currencyStyle: widget.currencyStyle,
                      decimalsStyle: widget.decimalsStyle,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        if (missingCurrencies.isNotEmpty)
          MissingRateHint(missing: missingCurrencies),
      ],
    );
  }
}

/// Tells that some money is not part of a total, because the exchange rates of
/// its currencies are unknown. Tap it to add them.
class MissingRateHint extends StatelessWidget {
  const MissingRateHint({super.key, required this.missing});

  final Set<String> missing;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: Translations.of(
        context,
      ).currencies.missing_rates_hint(currencies: missing.join(', ')),
      child: InkResponse(
        radius: 18,
        onTap: () => RouteUtils.pushRoute(const CurrencyManagerPage()),
        child: const Padding(
          padding: EdgeInsets.all(4),
          child: Icon(Icons.info_outline, size: 16, color: Colors.amber),
        ),
      ),
    );
  }
}
