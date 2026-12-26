import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';

import 'binance_api_client.dart';
import 'binance_api_exception.dart';
import 'binance_sync_state.dart';

/// Keeps the balance of the Binance account equal to the real one.
///
/// The balance of an account is its initial value plus its transactions, so the
/// initial value is what is left: the real balance minus the transactions that
/// are already in the app.
class BinanceBalance {
  BinanceBalance(this.db, this._client) : _state = BinanceSyncState(db);

  final AppDB db;
  final BinanceApiClient _client;
  final BinanceSyncState _state;

  static const _accountName = 'binance';
  static const _dollars = {'USD', 'USDT', 'USDC', 'BUSD', 'FDUSD'};

  /// Binance answers this when the API key has no access to something.
  static const _notAllowed = -2015;

  /// Reads the real balance and saves it. It throws if any part of it could not
  /// be read, so an incomplete balance is never saved.
  ///
  /// The first time, it only touches an account without transactions and without
  /// an initial value, since those are of the user. [force] skips that check:
  /// the user has asked for it.
  ///
  /// Returns whether there is an account that now has the real balance.
  Future<bool> sync({bool force = false}) async {
    final account = await _findAccount();
    if (account == null) return false;

    if (!force &&
        await _state.getBalanceDate(account.id) == null &&
        (account.iniValue != 0 || await _hasTransactions(account.id))) {
      return false;
    }

    final readAt = DateTime.now();
    final realBalance = await _readRealBalance();

    await db.transaction(() async {
      final difference = realBalance - await _shownBalance(account.id);
      if (difference.abs() >= 0.01)
        await _addToInitialValue(account, difference);

      await _state.setBalanceDate(account.id, readAt);
    });
    return true;
  }

  /// Runs [save], which adds a movement reported by Binance, without changing
  /// the balance if Binance had already counted that movement.
  Future<void> addMovement({
    required String accountId,
    required DateTime date,
    required Future<void> Function() save,
  }) => db.transaction(() async {
    final balanceDate = await _state.getBalanceDate(accountId);

    if (balanceDate == null || date.isAfter(balanceDate)) return save();

    final before = await _shownBalance(accountId);
    await save();
    final difference = before - await _shownBalance(accountId);

    final account = await (db.select(
      db.accounts,
    )..where((a) => a.id.equals(accountId))).getSingle();
    await _addToInitialValue(account, difference);
  });

  Future<AccountInDB?> _findAccount() async =>
      (await (db.select(db.accounts)
                ..where(
                  (a) =>
                      a.name.lower().equals(_accountName) &
                      a.currencyId.equals('USD') &
                      a.closingDate.isNull(),
                )
                ..orderBy([(a) => OrderingTerm.asc(a.displayOrder)]))
              .get())
          .firstOrNull;

  Future<bool> _hasTransactions(String accountId) async =>
      (await (db.select(db.transactions)
                ..where(
                  (t) =>
                      t.accountID.equals(accountId) |
                      t.receivingAccountID.equals(accountId),
                )
                ..limit(1))
              .get())
          .isNotEmpty;

  Future<double> _shownBalance(String accountId) => AccountService.instance
      .getAccountsMoney(
        accountIds: [accountId],
        convertToPreferredCurrency: false,
      )
      .first;

  Future<void> _addToInitialValue(AccountInDB account, double value) async {
    await (db.update(db.accounts)..where((a) => a.id.equals(account.id))).write(
      AccountsCompanion(iniValue: Value(account.iniValue + value)),
    );
    // The balances are also a result of the transactions
    db.markTablesUpdated([db.accounts, db.transactions]);
  }

  Future<double> _readRealBalance() async {
    final spot = await _client.getSpotAccount();
    final amounts = <String, double>{};

    void add(Object? wallet) {
      for (final item in List<Map<String, dynamic>>.from(
        wallet as List? ?? const [],
      )) {
        final asset = '${item['asset'] ?? ''}'.toUpperCase();
        final total = [
          for (final field in ['free', 'locked', 'freeze', 'withdrawing'])
            double.tryParse('${item[field]}') ?? 0,
        ].sum;

        if (asset.isNotEmpty && total > 0) {
          amounts.update(asset, (v) => v + total, ifAbsent: () => total);
        }
      }
    }

    add(spot['balances']);

    try {
      add(await _client.getFundingAsset());
    } on BinanceApiException catch (e) {
      // The key can be valid for Spot only. Any other error is temporary.
      if (e.code != _notAllowed) rethrow;
      debugPrint('BinanceBalance: without access to Funding, using Spot only');
    }

    var total = 0.0;
    for (final MapEntry(key: asset, value: amount) in amounts.entries) {
      total += _dollars.contains(asset)
          ? amount
          : amount * await _client.getAssetPriceInUsdt(asset);
    }
    return total;
  }
}
