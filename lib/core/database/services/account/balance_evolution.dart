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
}) {
  final openings = accounts.sortedBy((account) => account.date);

  return Rx.combineLatest2(
    watchBalanceChanges(
      filters.copyWith(
        accountsIDs: accounts.map((e) => e.id).toList(),
        maxDate: dates.last,
        untilNow: dates.last == null,
        respectTrackedSince: true,
      ),
    ),
    ExchangeRateService.instance.watchRates(),
    (changes, rates) {
      final balance = <String, double>{};
      var nextChange = 0;
      var nextOpening = 0;

      return dates.map((date) {
        final openedUntil = date ?? DateTime.now();

        while (nextOpening < openings.length &&
            !openings[nextOpening].date.isAfter(openedUntil)) {
          final account = openings[nextOpening++];
          balance.addAmount(account.currencyId, account.iniValue);
        }

        while (nextChange < changes.length &&
            (date == null || changes[nextChange].date.isBefore(date))) {
          final change = changes[nextChange++];
          balance.addAmount(change.currency, change.amount);
        }

        return rates
            .convertAll(
              balance,
              to:
                  appStateSettings[SettingKey.preferredCurrency] ??
                  ExchangeRateTable.baseCurrency,
              source: appStateSettings[SettingKey.preferredRateSource],
              date: date,
              oldestIfMissing: date != null,
            )
            .total
            .roundWithDecimals(8);
      }).toList();
    },
  );
}
