import 'package:flutter/material.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/animations/animated_expanded.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/tappable.dart';

class TransactionAmountDisplay extends StatelessWidget {
  const TransactionAmountDisplay({
    super.key,
    required this.transactionType,
    required this.transactionValue,
    required this.fromAccount,
    required this.onTap,
    this.currency,
  });

  final TransactionType transactionType;
  final double transactionValue;
  final Account? fromAccount;
  final VoidCallback onTap;

  /// The one of the amount. By default, the one of the account.
  final CurrencyInDB? currency;

  @override
  Widget build(BuildContext context) {
    final color = transactionType.color(context);
    final currency = this.currency ?? fromAccount?.currency;
    final colors = Theme.of(context).colorScheme;
    // Transfers are not money that comes in nor that goes out
    final amountColor = transactionType.isTransfer ? colors.onSurface : color;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Tappable(
        bgColor: color.withValues(alpha: 0.1),
        onTap: onTap,
        borderRadius: BorderRadius.circular(getCardBorderRadius()),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 12,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: IconDisplayer(
                      key: ValueKey(transactionType.mathIcon.toString()),
                      mainColor: color,
                      secondaryColor: color.withValues(alpha: 0.16),
                      padding: 6,
                      borderRadius: 999,
                      icon: transactionType.mathIcon,
                    ),
                  ),
                  Flexible(
                    // Smaller when there is no space, and never cut
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedDefaultTextStyle(
                        style: Theme.of(context).textTheme.headlineLarge!
                            .copyWith(
                              fontSize: transactionValue >= 1000
                                  ? transactionValue >= 1000000
                                        ? 28
                                        : 34
                                  : 38,
                            ),
                        duration: const Duration(milliseconds: 200),
                        child: Builder(
                          builder: (context) {
                            final bigTextStyle = TextStyle(
                              fontWeight: FontWeight.bold,
                              color: amountColor,
                            );

                            return CurrencyDisplayer(
                              amountToConvert: transactionValue,
                              currency: currency,
                              currencyStyle: bigTextStyle,
                              integerStyle: bigTextStyle,
                              followPrivateMode: false,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (currency != null)
                StreamBuilder<double?>(
                  stream: ExchangeRateService.instance
                      .calculateExchangeRateToPreferredCurrency(
                        fromCurrency: currency.code,
                        amount: transactionValue,
                      ),
                  builder: (context, exchangeRateSnapshot) {
                    final shouldHide =
                        !exchangeRateSnapshot.hasData ||
                        exchangeRateSnapshot.data == null ||
                        exchangeRateSnapshot.data == transactionValue;

                    final valueInPrefCurrencyIndicator = Column(
                      children: [
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          spacing: 4,
                          children: [
                            Icon(
                              Icons.swap_horizontal_circle_rounded,
                              size: 14,
                              color: colors.onSurfaceVariant,
                            ),
                            CurrencyDisplayer(
                              amountToConvert: exchangeRateSnapshot.data ?? 0,
                              integerStyle: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(color: colors.onSurfaceVariant),
                              followPrivateMode: false,
                            ),
                          ],
                        ),
                      ],
                    );

                    return AnimatedSizeSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: !shouldHide
                          ? valueInPrefCurrencyIndicator
                          : const SizedBox.shrink(),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
