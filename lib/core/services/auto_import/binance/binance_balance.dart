import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'binance_api_client.dart';
import 'binance_api_exception.dart';
import 'binance_sync_state.dart';

/// Keeps the balance of the Binance account equal to the real one.
///
/// The balance of an account is its initial value, or the one of its last
/// correction, plus its transactions after it. So what is adjusted is that
/// correction, or the initial value without one.
class BinanceBalance {
  BinanceBalance(this.db, {FirebaseSyncService? sync})
    : _state = BinanceSyncState(db),
      _corrections = BalanceCorrectionService(db),
      _sync = sync;

  final AppDB db;
  final BinanceSyncState _state;
  final BalanceCorrectionService _corrections;

  /// The one of the app unless the tests set another.
  final FirebaseSyncService? _sync;

  static const _accountName = 'binance';
  static const _dollars = {'USD', 'USDT', 'USDC', 'BUSD', 'FDUSD'};

  /// Binance answers this when the API key has no access to something.
  static const _notAllowed = -2015;

  /// The versions before this one left it in the preferences when they started.
  static const _oldVersionKey = 'migration_invert_exchange_rates_v1';

  /// Reads the real balance and saves it. It throws if any part of it could not
  /// be read, so an incomplete balance is never saved.
  ///
  /// The first time, it only touches an account without transactions, initial
  /// value and corrections, since those are of the user. [force] skips that
  /// check: the user has asked for it, and it is saved as a correction.
  ///
  /// Returns whether there is an account that now has the real balance.
  Future<bool> sync(BinanceApiClient client, {bool force = false}) async {
    final generation = db.dataGeneration;
    final account = await _findAccount();
    if (account == null) return false;

    final prefs = await SharedPreferences.getInstance();
    // The versions that kept the cursors in the preferences also wrote the
    // initial value of the accounts without transactions
    final oldKeys = prefs.getKeys().where(
      (k) => k.startsWith(BinanceSyncState.oldCursorsPrefix),
    );

    if (!force && await _state.getBalanceDate(account.id) == null) {
      final isIniValueOfUser = account.iniValue != 0 && oldKeys.isEmpty;
      if (isIniValueOfUser ||
          await _hasTransactions(account.id) ||
          await _corrections.watchLatest(account.id).first != null) {
        return false;
      }
    }

    final readAt = DateTime.now();
    final realBalance = await _readRealBalance(client);

    final isSaved = await db.transaction(() async {
      // The account was checked before all the data was replaced
      if (generation != db.dataGeneration) return false;
      // While the user chooses between a restored backup and the cloud, what is
      // written would win over the cloud
      if (!force &&
          await (_sync ?? FirebaseSyncService.instance).isWaitingForChoice()) {
        return false;
      }

      // Like any correction of the user, it does not change the past
      if (force) {
        await _corrections.add(account.id, realBalance, date: readAt);
      }
      final difference = realBalance - await _shownBalance(account.id);
      if (difference.abs() >= 0.01) await _shift(account.id, difference);

      await _state.setBalanceDate(account.id, readAt);
      return true;
    });
    if (!isSaved) return false;

    for (final key in oldKeys.toList()) {
      await prefs.remove(key);
    }
    return true;
  }

  /// Whether the balance of [accountId] is kept equal to the one of Binance.
  Future<bool> follows(String accountId) async =>
      (await _findAccount())?.id == accountId &&
      await _state.getBalanceDate(accountId) != null;

  /// Whether the balance of [accountId] already had a movement that Binance
  /// reports at [date].
  Future<bool> hasCounted(String accountId, DateTime date) async {
    final balanceDate = await _state.getBalanceDate(accountId);
    return balanceDate != null && !date.isAfter(balanceDate);
  }

  /// The versions that kept the cursors in the preferences also wrote the balance
  /// of the account without transactions: it has everything until the last one.
  /// Without this date, what is saved before the first reading would be taken off
  /// twice, and the balance would not be followed anymore.
  ///
  /// Binance Pay and the withdrawals never left a cursor. For them it is enough
  /// that such a version was reading Binance, which is only asked once: what is
  /// written later is of the user. [fromOldBackup] says that the data was just
  /// restored from a backup of such a version.
  Future<void> adoptOldBalance({bool fromOldBackup = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final isOld = fromOldBackup || prefs.getBool(_oldVersionKey) == true;
    if (isOld) await _rejectDismissed();

    var last = [
      for (final key in prefs.getKeys())
        if (key.startsWith(BinanceSyncState.oldCursorsPrefix))
          ?prefs.getInt(key),
    ].maxOrNull;
    if (isOld &&
        appStateSettings[SettingKey.autoImportEnabled] == '1' &&
        appStateSettings[SettingKey.binanceApiEnabled] == '1') {
      last ??= DateTime.now().millisecondsSinceEpoch;
    }

    if (last != null) {
      final date = DateTime.fromMillisecondsSinceEpoch(last);
      await db.transaction(() async {
        final account = await _findAccount();
        if (account == null ||
            await _state.getBalanceDate(account.id) != null ||
            await _hasTransactions(account.id)) {
          return;
        }
        await _state.setBalanceDate(account.id, date);
      });
    }
    await prefs.remove(_oldVersionKey);
  }

  /// The old versions saved as duplicates what they dismissed by themselves,
  /// without showing it. It stays, so it is not proposed again.
  Future<void> _rejectDismissed() =>
      (db.update(db.pendingImports)..where(
            (p) =>
                p.channel.equals(CaptureChannel.api.dbValue) &
                p.status.equals(TransactionProposalStatus.duplicate.dbValue),
          ))
          .write(
            PendingImportsCompanion(
              status: Value(TransactionProposalStatus.rejected.dbValue),
            ),
          );

  /// Runs [save], which adds a movement reported by Binance to [accountIds],
  /// without changing the balances that had already counted that movement.
  Future<void> addMovement({
    required Set<String> accountIds,
    required DateTime date,
    required Future<void> Function() save,
  }) => db.transaction(() async {
    await adoptOldBalance();
    final alreadyCounted = <String, double>{};
    for (final id in accountIds) {
      if (await hasCounted(id, date)) {
        alreadyCounted[id] = await _shownBalance(id);
      }
    }

    await save();

    for (final MapEntry(key: id, value: balance) in alreadyCounted.entries) {
      final difference = balance - await _shownBalance(id);
      if (difference.abs() >= 1e-8) await _shift(id, difference);
    }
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

  /// Moves the balance of [accountId] from its last correction on by [value],
  /// or its initial one without corrections.
  Future<void> _shift(String accountId, double value) async {
    final correction = await _corrections.watchLatest(accountId).first;
    if (correction != null) {
      await (db.update(
        db.balanceCorrections,
      )..where((c) => c.id.equals(correction.id))).write(
        BalanceCorrectionsCompanion(balance: Value(correction.balance + value)),
      );
      return;
    }

    await (db.update(db.accounts)..where((a) => a.id.equals(accountId))).write(
      AccountsCompanion.custom(
        iniValue: db.accounts.iniValue + Variable(value),
      ),
    );
    // The balances are also a result of the transactions
    db.markTablesUpdated([db.accounts, db.transactions]);
  }

  Future<double> _readRealBalance(BinanceApiClient client) async {
    final spot = await client.getSpotAccount();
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
      add(await client.getFundingAsset());
    } on BinanceApiException catch (e) {
      // The key can be valid for Spot only. Any other error is temporary.
      if (e.code != _notAllowed) rethrow;
      debugPrint('BinanceBalance: without access to Funding, using Spot only');
    }

    var total = 0.0;
    for (final MapEntry(key: asset, value: amount) in amounts.entries) {
      total += _dollars.contains(asset)
          ? amount
          : amount * await client.getAssetPriceInUsdt(asset);
    }
    return total;
  }
}
