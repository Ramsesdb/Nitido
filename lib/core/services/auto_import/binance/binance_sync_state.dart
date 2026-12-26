import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';

/// How far each list of movements of Binance has been read, and the accounts
/// whose balance is the one of Binance.
///
/// It lives in the database, next to the movements: a restored backup reads
/// again what it does not have.
class BinanceSyncState {
  BinanceSyncState(this.db);

  final AppDB db;

  /// Everything before this moment is already in the database.
  Future<DateTime?> getCursor(String endpoint) async {
    final millis = (await _read())['cursors']?[endpoint] as int?;
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  Future<void> setCursor(String endpoint, DateTime cursor) =>
      _set('cursors', endpoint, cursor);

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
