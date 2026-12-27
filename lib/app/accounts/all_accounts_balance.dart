import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/accounts/account_form.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/currency/currency.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/presentation/widgets/animated_progress_bar.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/fit_words.dart';
import 'package:nitido/core/presentation/widgets/title_and_amount.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';

import '../../core/presentation/widgets/number_ui_formatters/currency_displayer.dart';

class AccountWithMoney {
  /// The money in the preferred currency, or `null` without an exchange rate.
  final double? moneyConverted;

  /// The money in the currency of the account.
  final double moneyNative;
  final Account account;

  AccountWithMoney({
    required this.moneyConverted,
    required this.moneyNative,
    required this.account,
  });
}

class CurrencyWithMoney {
  /// The money in the preferred currency, or `null` without an exchange rate.
  final double? moneyConverted;

  /// The money in this currency.
  final double moneyNative;
  final CurrencyInDB currency;

  CurrencyWithMoney({
    required this.moneyConverted,
    required this.moneyNative,
    required this.currency,
  });
}

/// The ones that have more money first, and then the ones that can not be
/// compared because their exchange rate is unknown.
int _compareMoney(double? a, double? b) => a == null || b == null
    ? (a == null ? 1 : 0) - (b == null ? 1 : 0)
    : b.compareTo(a);

class AllAccountBalancePage extends StatefulWidget {
  const AllAccountBalancePage({
    super.key,
    this.date,
    this.filters = const TransactionFilterSet(),
  });

  /// The balances until then, or the ones of now.
  final DateTime? date;

  final TransactionFilterSet filters;

  @override
  State<AllAccountBalancePage> createState() => _AllAccountBalancePageState();
}

class _AllAccountBalancePageState extends State<AllAccountBalancePage> {
  Stream<List<AccountWithMoney>> getAccountsWithMoney(
    DateTime? date, {
    TransactionFilterSet filters = const TransactionFilterSet(),
  }) => filters.accounts().switchMap((all) {
    final accounts = all
        .where(
          (element) =>
              !element.isClosed ||
              element.closingDate!.compareTo(date ?? DateTime.now()) >= 0,
        )
        .toList();
    if (accounts.isEmpty) return Stream.value(<AccountWithMoney>[]);

    final preferredCurrency =
        appStateSettings[SettingKey.preferredCurrency] ??
        ExchangeRateTable.baseCurrency;

    return Rx.combineLatest2(
      ExchangeRateService.instance.watchRates(),
      Rx.combineLatestList([
        for (final account in accounts)
          AccountService.instance.getAccountMoney(
            account: account,
            trFilters: filters,
            date: date,
          ),
      ]),
      (rates, money) => [
        for (final (i, account) in accounts.indexed)
          AccountWithMoney(
            moneyNative: money[i],
            // Without money, there is nothing to convert
            moneyConverted: money[i] == 0
                ? 0
                : rates.convert(
                    money[i],
                    from: account.currencyId,
                    to: preferredCurrency,
                    date: date,
                    source: appStateSettings[SettingKey.preferredRateSource],
                    oldestIfMissing: true,
                  ),
            account: account,
          ),
      ].sorted((a, b) => _compareMoney(a.moneyConverted, b.moneyConverted)),
    );
  });

  List<CurrencyWithMoney> getCurrenciesWithMoney(
    List<AccountWithMoney> accountsWithMoney,
  ) => accountsWithMoney
      .groupListsBy((account) => account.account.currencyId)
      .values
      .map((accounts) {
        final converted = accounts.map((a) => a.moneyConverted);

        return CurrencyWithMoney(
          currency: accounts.first.account.currency,
          moneyNative: accounts.map((a) => a.moneyNative).sum,
          moneyConverted: converted.contains(null)
              ? null
              : converted.nonNulls.sum,
        );
      })
      .sorted((a, b) => _compareMoney(a.moneyConverted, b.moneyConverted));

  /// The part of the total that some money is. Without its exchange rate they
  /// can not be compared.
  Widget _buildShare(double? money, double totalMoney) {
    if (money == null) {
      return Text(
        t.currencies.exchange_rate_not_available,
        style: Theme.of(context).textTheme.labelSmall!.copyWith(
          color: Theme.of(context).colorScheme.error,
        ),
      );
    }

    return AnimatedProgressBar(
      value: (money / (totalMoney == 0 ? 1 : totalMoney)).clamp(0, 1),
    );
  }

  /// Of the name and the money of a row.
  static const _rowStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);

  /// The name of a row and its money, which goes below a long name.
  Widget _rowTitle(String name, Widget money) => TitleAndAmount(
    titleShare: 0.55,
    spacing: 6,
    crossAxisAlignment: CrossAxisAlignment.center,
    title: FitWords(
      minScale: 0.6,
      child: Text(
        name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: _rowStyle,
      ),
    ),
    amount: money,
  );

  Widget emptyAccountsIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Text(t.account.no_accounts, textAlign: TextAlign.center),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder(
      stream: getAccountsWithMoney(widget.date, filters: widget.filters),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }
        final accounts = snapshot.data!;

        final totalMoney = accounts.map((e) => e.moneyConverted).nonNulls.sum;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardWithHeader(
              title: t.stats.balance_by_account,
              subtitle: t.stats.balance_by_account_subtitle,
              bodyPadding: const EdgeInsets.only(bottom: 0, top: 8),
              body: accounts.isEmpty
                  ? emptyAccountsIndicator()
                  : ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final accountWithMoney = accounts[index];

                        return ListTile(
                          titleAlignment: ListTileTitleAlignment.center,
                          minTileHeight: 56,
                          leading: accountWithMoney.account.displayIcon(
                            context,
                          ),
                          onTap: () => RouteUtils.pushRoute(
                            AccountFormPage(account: accountWithMoney.account),
                          ),
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _rowTitle(
                                accountWithMoney.account.name,
                                CurrencyDisplayer(
                                  amountToConvert:
                                      accountWithMoney.moneyConverted ??
                                      accountWithMoney.moneyNative,
                                  currency:
                                      accountWithMoney.moneyConverted == null
                                      ? accountWithMoney.account.currency
                                      : null,
                                  integerStyle: _rowStyle,
                                ),
                              ),
                              _buildShare(
                                accountWithMoney.moneyConverted,
                                totalMoney,
                              ),
                            ],
                          ),
                        );
                      },
                      separatorBuilder: (context, index) {
                        return const SizedBox(height: 2);
                      },
                      itemCount: accounts.length,
                      shrinkWrap: true,
                    ),
            ),
            const SizedBox(height: 16),
            CardWithHeader(
              title: t.stats.balance_by_currency,
              subtitle: t.stats.balance_by_currency_subtitle,
              bodyPadding: const EdgeInsets.symmetric(vertical: 4),
              body: Builder(
                builder: (context) {
                  final currenciesWithMoney = getCurrenciesWithMoney(accounts);

                  if (currenciesWithMoney.isEmpty) {
                    return emptyAccountsIndicator();
                  }

                  return ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      final currencyWithMoney = currenciesWithMoney[index];

                      final currency = currencyWithMoney.currency;
                      final converted = currencyWithMoney.moneyConverted;

                      return ListTile(
                        titleAlignment: ListTileTitleAlignment.center,
                        minTileHeight: 56,
                        leading: ClipRRect(
                          clipBehavior: Clip.hardEdge,
                          borderRadius: BorderRadius.circular(100),
                          child: Currency.fromDB(
                            currencyInDB: currency,
                          ).displayFlagIcon(size: 32),
                        ),
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _rowTitle(
                              currency.name,
                              CurrencyDisplayer(
                                amountToConvert: currencyWithMoney.moneyNative,
                                currency: currency,
                                integerStyle: _rowStyle,
                              ),
                            ),
                            if (converted != null &&
                                currency.code !=
                                    appStateSettings[SettingKey
                                        .preferredCurrency])
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                // Smaller when a big amount does not fit
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '≈ ',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelMedium,
                                      ),
                                      CurrencyDisplayer(
                                        amountToConvert: converted,
                                        integerStyle: Theme.of(
                                          context,
                                        ).textTheme.labelMedium!,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            _buildShare(converted, totalMoney),
                          ],
                        ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return const SizedBox.shrink();
                    },
                    itemCount: currenciesWithMoney.length,
                    shrinkWrap: true,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
