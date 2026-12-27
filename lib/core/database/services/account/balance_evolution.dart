import 'package:collection/collection.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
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
  final ids = accounts.map((e) => e.id).toList();

  return Rx.combineLatest2(
    watchBalanceChanges(
      filters.copyWith(
        accountsIDs: ids,
        maxDate: dates.last,
        untilNow: dates.last == null,
        respectTrackedSince: true,
      ),
    ),
    BalanceCorrectionService.instance.watch(ids),
    (changes, corrections) {
      final changesOf = changes.groupListsBy((change) => change.accountId);
      final correctionsOf = corrections.groupListsBy((c) => c.accountID);
      final money = {
        for (final account in accounts)
          account.id: _AccountMoney(
            account,
            changesOf[account.id] ?? const [],
            correctionsOf[account.id] ?? const [],
          ),
      };

      return dates.map((date) {
        final balance = <String, double>{};
        for (final account in accounts) {
          // Its time can be later today, and it is closed anyway
          final isClosed = date == null
              ? account.isClosed
              : account.closingDate?.isBefore(date) ?? false;
          if (isClosed && !withClosed) continue;
          balance.addAmount(account.currencyId, money[account.id]!.at(date));
        }

        // Without the dust of the sum, an empty currency is exactly zero
        return balance.map(
          (currency, amount) => MapEntry(currency, amount.roundWithDecimals(8)),
        );
      }).toList();
    },
  );
}

/// The money of an account: its initial balance, or the one of the last
/// correction, plus what has changed after it.
class _AccountMoney {
  _AccountMoney(this.account, this.changes, this.corrections);

  final Account account;

  /// Both from the oldest to the newest.
  final List<BalanceChange> changes;
  final List<BalanceCorrectionInDB> corrections;

  var _nextChange = 0;
  var _nextCorrection = 0;
  BalanceCorrectionInDB? _correction;
  var _moved = 0.0;

  /// The money at [date], now if it is null. Each date has to be after the one
  /// of the previous call.
  double at(DateTime? date) {
    final until = correctionsUntil(date);
    while (_nextCorrection < corrections.length &&
        (until == null || !corrections[_nextCorrection].date.isAfter(until))) {
      final correction = _correction = corrections[_nextCorrection++];
      // It has what changed until then
      _moved = 0;
      while (_nextChange < changes.length &&
          !changes[_nextChange].date.isAfter(correction.date)) {
        _nextChange++;
      }
    }

    while (_nextChange < changes.length &&
        (date == null || changes[_nextChange].date.isBefore(date))) {
      _moved += changes[_nextChange++].amount;
    }

    final isOpen = !account.date.isAfter(date ?? DateTime.now());
    return _moved + (isOpen ? _correction?.balance ?? account.iniValue : 0);
  }
}
