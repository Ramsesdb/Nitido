import 'package:flutter/material.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Lets the user say in which currency the amount of a recurrent transaction
/// was agreed. When it is not the one of the account, each payment is
/// calculated with the rate of its day.
class FixedAmountSelector extends StatelessWidget {
  const FixedAmountSelector({
    super.key,
    required this.accountCurrency,
    required this.currency,
    required this.source,
    required this.valueToday,
    required this.onCurrencySelected,
    required this.onSourceSelected,
  });

  final CurrencyInDB accountCurrency;

  /// The code of the currency of the agreed amount.
  final String currency;

  /// The Venezuelan market of the rate. Null when there are no bolivars.
  final RateSource? source;

  /// The amount in the currency of the account, or null without a rate.
  final double? valueToday;

  final ValueChanged<String> onCurrencySelected;
  final ValueChanged<RateSource> onSourceSelected;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final texts = t.transaction.fixed_amount;
    final isFixed = currency != accountCurrency.code;

    String label(String code) => switch (code) {
      _ when code == accountCurrency.code => accountCurrency.symbol,
      ExchangeRateTable.baseCurrency => texts.dollars,
      'EUR' => texts.euros,
      'VES' => texts.bolivars,
      _ => code,
    };

    return CardWithHeader(
      title: texts.title,
      bodyPadding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final code in {
                accountCurrency.code,
                ExchangeRateTable.baseCurrency,
                'EUR',
                'VES',
                currency,
              })
                ChoiceChip(
                  label: Text(label(code)),
                  selected: code == currency,
                  onSelected: (_) => onCurrencySelected(code),
                ),
            ],
          ),
          if (isFixed && source != null) ...[
            Text(texts.rate(currency: accountCurrency.symbol)),
            Wrap(
              spacing: 8,
              children: [
                for (final market in [RateSource.bcv, RateSource.paralelo])
                  ChoiceChip(
                    label: Text(market.displayName),
                    selected: market == source,
                    onSelected: (_) => onSourceSelected(market),
                  ),
              ],
            ),
          ],
          if (isFixed)
            if (valueToday case final value?)
              Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(texts.today),
                  CurrencyDisplayer(
                    amountToConvert: value,
                    currency: accountCurrency,
                    integerStyle: const TextStyle(fontWeight: FontWeight.w600),
                    followPrivateMode: false,
                  ),
                ],
              )
            else
              Text(t.currencies.exchange_rate_not_available),
        ],
      ),
    );
  }
}
