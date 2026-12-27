import 'package:flutter/material.dart';
import 'package:nitido/app/currencies/refresh_exchange_rates.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/core/utils/text_field_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Lets the user choose the exchange rate of a transaction: one that the app
/// already knows, or any other that they type.
///
/// Use other key for other currencies, to not keep the rate that was typed for
/// the previous ones.
class ExchangeRateSelector extends StatefulWidget {
  const ExchangeRateSelector({
    super.key,
    required this.fromCurrency,
    required this.toCurrency,
    required this.knownRates,
    required this.rate,
    required this.source,
    required this.onKnownRateSelected,
    required this.onRateTyped,
  });

  final String fromCurrency;
  final String toCurrency;

  /// Rates of the day of the transaction, by where they come from.
  final Map<RateSource, double> knownRates;

  /// The chosen rate: how much one [fromCurrency] unit is worth in
  /// [toCurrency]. The same goes for all the rates of this widget.
  final double? rate;

  /// Where [rate] comes from.
  final RateSource? source;

  final ValueChanged<RateSource> onKnownRateSelected;

  /// Gets `null` when what the user has typed is not a valid rate.
  final ValueChanged<double?> onRateTyped;

  @override
  State<ExchangeRateSelector> createState() => _ExchangeRateSelectorState();
}

class _ExchangeRateSelectorState extends State<ExchangeRateSelector> {
  static const _maxDecimals = 6;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  /// Whether the user types how many [ExchangeRateSelector.fromCurrency] units
  /// one [ExchangeRateSelector.toCurrency] is worth. See [formatRate].
  late final bool _isInverted = isEasierInverted(
    widget.rate,
    from: widget.fromCurrency,
  );

  bool get _isTyping => widget.source == RateSource.manual;

  @override
  void initState() {
    super.initState();
    _updateText();
  }

  @override
  void didUpdateWidget(covariant ExchangeRateSelector oldWidget) {
    super.didUpdateWidget(oldWidget);

    // It can also change because of the amount that the user has typed
    if (!_focusNode.hasFocus && widget.rate != oldWidget.rate) _updateText();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _updateText() {
    final rate = widget.rate;

    _controller.text = rate == null
        ? ''
        : formatDecimalsForField(_isInverted ? 1 / rate : rate, _maxDecimals);
  }

  void _onTextChanged(String text) {
    final value = parseTypedAmount(text, decimalPlaces: _maxDecimals);

    widget.onRateTyped(
      value == null || value <= 0
          ? null
          : _isInverted
          ? 1 / value
          : value,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    final rate = widget.rate;
    final prefix = _isInverted ? widget.toCurrency : widget.fromCurrency;
    final suffix = _isInverted ? widget.fromCurrency : widget.toCurrency;

    return CardWithHeader(
      title: t.transaction.form.rate_applied,
      bodyPadding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final source in widget.knownRates.keys)
                      if (source != RateSource.manual)
                        ChoiceChip(
                          label: Text(source.displayName),
                          selected: widget.source == source,
                          onSelected: (_) {
                            _focusNode.unfocus();
                            widget.onKnownRateSelected(source);
                          },
                        ),
                    ChoiceChip(
                      label: Text(RateSource.manual.displayName),
                      selected: _isTyping,
                      onSelected: (_) {
                        widget.onRateTyped(rate);
                        _focusNode.requestFocus();
                      },
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: t.currencies.exchange_rate_refresh.title,
                onPressed: () => refreshExchangeRates(context),
              ),
            ],
          ),
          if (_isTyping)
            TextFormField(
              controller: _controller,
              focusNode: _focusNode,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              // The form is not saved with a rate that cannot be read
              validator: (value) =>
                  amountValidator(value, decimalPlaces: _maxDecimals),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: InputDecoration(
                labelText: t.currencies.exchange_rate,
                floatingLabelBehavior: FloatingLabelBehavior.always,
                prefixText: '1 $prefix = ',
                suffixText: suffix,
              ),
              onChanged: _onTextChanged,
            )
          else
            Text(
              rate == null
                  ? t.currencies.exchange_rate_not_available
                  : formatRate(
                      rate,
                      from: widget.fromCurrency,
                      to: widget.toCurrency,
                    ),
              style: Theme.of(context).textTheme.titleSmall,
            ),
        ],
      ),
    );
  }
}
