import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How far each list of movements of Binance has been read, and the accounts
/// whose balance is the one of Binance.
///
/// It lives in the database, next to the movements: a restored backup reads
/// again what it does not have.
class BinanceSyncState {
  BinanceSyncState(this.db);

  final AppDB db;

  /// The older versions kept the cursors in the preferences, with other names.
  static const oldCursorsPrefix = 'binance_lastsync_';
  static const _oldNames = {
    'binance:c2c_p2p': 'c2c',
    'binance:fiat_order_deposit': 'fiat_orders_deposit',
    'binance:fiat_order_withdraw': 'fiat_orders_withdraw',
    'binance:fiat_payment': 'fiat_payments',
    'binance:pay': 'pay',
    'binance:deposit': 'deposit',
    'binance:withdraw': 'withdraw',
  };

  /// Continues where an older version stopped, for the lists without a cursor.
  ///
  /// Some lists were never read right and have no old cursor. They start where
  /// the last one of the others did, which is when the app was last used. At
  /// least a month is read, as in the first time, and at most a year.
  Future<void> migrateOldCursors() async {
    final prefs = await SharedPreferences.getInstance();
    final oldCursors = {
      for (final key in prefs.getKeys())
        if (key.startsWith(oldCursorsPrefix))
          key.substring(oldCursorsPrefix.length): ?prefs.getInt(key),
    };
    final latest = oldCursors.values.maxOrNull;
    if (latest == null) return;

    final now = DateTime.now();
    final oldest = now.subtract(const Duration(days: 365));
    final newest = now.subtract(const Duration(days: 30));

    await db.transaction(() async {
      for (final MapEntry(key: endpoint, value: oldName) in _oldNames.entries) {
        if (await getCursor(endpoint) != null) continue;

        final cursor = DateTime.fromMillisecondsSinceEpoch(
          oldCursors[oldName] ?? latest,
        );
        await setCursor(
          endpoint,
          cursor.isBefore(oldest)
              ? oldest
              : cursor.isAfter(newest)
              ? newest
              : cursor,
        );
      }
    });
  }

  /// Everything before this moment is already in the database.
  Future<DateTime?> getCursor(String endpoint) async {
    final millis = (await _read())['cursors']?[endpoint] as int?;
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  /// With the [generation] of the data that was read to get the [cursor], it is
  /// not saved if the data was replaced meanwhile.
  Future<void> setCursor(String endpoint, DateTime cursor, {int? generation}) =>
      db.transaction(() async {
        if (generation != null && generation != db.dataGeneration) return;
        await _set('cursors', endpoint, cursor);
      });

  /// When the balance of the account was read for the last time, or null if the
  /// balance is up to the user.
  Future<DateTime?> getBalanceDate(String accountId) async {
    final millis = (await _read())['balances']?[accountId] as int?;
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> setBalanceDate(String accountId, DateTime date) =>
      _set('balances', accountId, date);

  Future<void> _set(String group, String key, DateTime date) =>
      db.transaction(() async {
        final state = await _read();
        (state[group] ??= {})[key] = date.millisecondsSinceEpoch;

        await db
            .into(db.appData)
            .insertOnConflictUpdate(
              AppDataData(
                appDataKey: AppDataKey.binanceSync,
                appDataValue: jsonEncode(state),
              ),
            );
      });

  Future<Map<String, Map<String, dynamic>>> _read() async {
    final row =
        await (db.select(db.appData)
              ..where((t) => t.appDataKey.equalsValue(AppDataKey.binanceSync)))
            .getSingleOrNull();

    return {
      for (final MapEntry(:key, :value)
          in (jsonDecode(row?.appDataValue ?? '{}') as Map<String, dynamic>)
              .entries)
        key: Map<String, dynamic>.from(value as Map),
    };
  }
}
