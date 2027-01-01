import 'package:collection/collection.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:rxdart/rxdart.dart';

/// The accounts that Hidden Mode lets show. Also the closed ones, which had
/// money in the past: without them, moving it to another account and closing
/// the old one would look like a gain in the history.
Stream<List<Account>> watchVisibleAccounts() {
  return Rx.combineLatest2<List<Account>, List<String>, List<Account>>(
    AccountService.instance.getAccounts(),
    HiddenModeService.instance.visibleAccountIdsStream,
    (accounts, visibleIds) {
      final visibleSet = visibleIds.toSet();
      return accounts
          .where((a) => visibleSet.contains(a.id))
          .toList(growable: false);
    },
  ).distinct(
    // Every transaction makes the accounts emit again
    (a, b) =>
        const ListEquality<(String, DateTime, DateTime?, String, double)>()
            .equals(_relevantData(a), _relevantData(b)),
  );
}

/// What the figures use of each account
List<(String, DateTime, DateTime?, String, double)> _relevantData(
  List<Account> accounts,
) => [
  for (final account in accounts)
    (
      account.id,
      account.date,
      account.closingDate,
      account.currencyId,
      account.iniValue,
    ),
];

/// The money that there is now in each currency, and the rates to convert it.
typedef VisibleBalance = ({
  Map<String, double> balance,
  ExchangeRateTable rates,
});

/// The balance of the accounts that can be shown. Every total of the dashboard
/// comes from here, so another currency or another market do not need more
/// queries.
Stream<VisibleBalance> watchVisibleBalance() => Rx.combineLatest2(
  watchVisibleAccounts().switchMap(
    (accounts) => AccountService.instance.getNativeBalances(
      accountIds: [
        for (final account in accounts)
          if (!account.isClosed) account.id,
      ],
    ),
  ),
  ExchangeRateService.instance.watchRates(),
  (balance, rates) => (balance: balance, rates: rates),
);
