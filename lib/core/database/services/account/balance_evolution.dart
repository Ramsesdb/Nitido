import 'package:collection/collection.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/transaction/balance_changes.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/numbers.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:rxdart/rxdart.dart';

/// Money of [accounts] on each of the [dates], in the preferred currency.
///
/// The values are the ones of [AccountService.getAccountsMoney], but all of
/// them come from the same few queries. The [dates] must be sorted, and only
/// the last one can be null, which means now.
Stream<List<double>> watchBalanceEvolution({
  required List<Account> accounts,
  required List<DateTime?> dates,
  TransactionFilterSet filters = const TransactionFilterSet(),
}) => Rx.combineLatest2(
  watchNativeBalanceEvolution(
    accounts: accounts,
    dates: dates,
    filters: filters,
    withClosed: true,
  ),
  ExchangeRateService.instance.watchRates(),
  (balances, rates) => [
    for (final (index, balance) in balances.indexed)
      rates
          .convertAll(
            balance,
            to:
                appStateSettings[SettingKey.preferredCurrency] ??
                ExchangeRateTable.baseCurrency,
            source: appStateSettings[SettingKey.preferredRateSource],
            date: dates[index],
            oldestIfMissing: dates[index] != null,
          )
          .total
          .roundWithDecimals(8),
  ],
);

/// Money of [accounts] on each of the [dates] by currency, without converting
/// anything. An account does not count after it is closed, and now only the open
/// ones do, as in the total of the dashboard. With [withClosed] they always
/// count, as in [AccountService.getAccountsMoney].
Stream<List<Map<String, double>>> watchNativeBalanceEvolution({
  required List<Account> accounts,
  required List<DateTime?> dates,
  TransactionFilterSet filters = const TransactionFilterSet(),
  bool withClosed = false,
}) {
  final openings = accounts.sortedBy((account) => account.date);

  return watchBalanceChanges(
    filters.copyWith(
      accountsIDs: accounts.map((e) => e.id).toList(),
      maxDate: dates.last,
      untilNow: dates.last == null,
      respectTrackedSince: true,
    ),
  ).map((changes) {
    final money = <String, double>{};
    var nextChange = 0;
    var nextOpening = 0;

    return dates.map((date) {
      final until = date ?? DateTime.now();

      while (nextOpening < openings.length &&
          !openings[nextOpening].date.isAfter(until)) {
        final account = openings[nextOpening++];
        money.addAmount(account.id, account.iniValue);
      }

      while (nextChange < changes.length &&
          (date == null || changes[nextChange].date.isBefore(date))) {
        final change = changes[nextChange++];
        money.addAmount(change.accountId, change.amount);
      }

      final balance = <String, double>{};
      for (final account in accounts) {
        // Its time can be later today, and it is closed anyway
        final isClosed = date == null
            ? account.isClosed
            : account.closingDate?.isBefore(date) ?? false;
        if (isClosed && !withClosed) continue;
        balance.addAmount(account.currencyId, money[account.id] ?? 0);
      }

      // Without the dust of the sum, an empty currency is exactly zero
      return balance.map(
        (currency, amount) => MapEntry(currency, amount.roundWithDecimals(8)),
      );
    }).toList();
  });
}
