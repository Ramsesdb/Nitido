import 'package:flutter/material.dart';
import 'package:nitido/app/home/dashboard_widgets/dashboard_scope.dart';
import 'package:nitido/app/home/widgets/converted_amount.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/currency/currency_display_policy_resolver.dart';
import 'package:rxdart/rxdart.dart';

/// What is shown of each account of the dashboard, besides its money.
typedef AccountFigures = ({bool currency, bool change, bool equivalent});

const AccountFigures defaultAccountFigures = (
  currency: true,
  change: true,
  equivalent: false,
);

/// The money of an [account] in the other currency of the user. Nothing when
/// there is no other one, or its rate is unknown.
class AccountEquivalent extends StatefulWidget {
  const AccountEquivalent({
    super.key,
    required this.account,
    required this.balance,
  });

  final Account account;
  final Stream<double> balance;

  @override
  State<AccountEquivalent> createState() => _AccountEquivalentState();
}

class _AccountEquivalentState extends State<AccountEquivalent> {
  final _rates = Rx.combineLatest2(
    ExchangeRateService.instance.watchRates(),
    CurrencyDisplayPolicyResolver.instance.watch(),
    (rates, policy) => (rates: rates, currencies: policy.displayCurrencies()),
  );

  @override
  Widget build(BuildContext context) {
    final source =
        DashboardScope.maybeOf(context)?.rateSource ??
        appStateSettings[SettingKey.preferredRateSource];

    return StreamBuilder(
      stream: _rates,
      builder: (context, ratesSnapshot) => StreamBuilder(
        stream: widget.balance,
        builder: (context, snapshot) {
          final amount = snapshot.data;
          final currency = widget.account.currencyId;
          final to = ratesSnapshot.data?.currencies
              .where((code) => code != currency)
              .firstOrNull;
          if (amount == null || to == null) return const SizedBox.shrink();

          final converted = ratesSnapshot.data!.rates.convertAll(
            {currency: amount},
            to: to,
            source: source,
          );
          if (converted.missingCurrencies.isNotEmpty) {
            return const SizedBox.shrink();
          }

          return ConvertedAmountText(
            amount: converted,
            currencyCode: to,
            prefix: '≈ ',
            compactView: converted.total.abs() >= 1e7,
            integerStyle: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          );
        },
      ),
    );
  }
}
