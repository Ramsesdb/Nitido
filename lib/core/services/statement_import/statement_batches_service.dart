import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/core/utils/uuid.dart';

class StatementBatchesService {
  StatementBatchesService({AppDB? database}) : _db = database ?? AppDB.instance;

  static final StatementBatchesService instance = StatementBatchesService();

  final AppDB _db;

  /// Saves the transactions of an import and, at once, the dates that the
  /// account needs to have them. The dates that are null do not change.
  ///
  /// [initialBalanceChange] is added to the initial balance of the account, to
  /// keep in it the transactions that stop counting with the new dates.
  Future<String> commit({
    required String accountId,
    required List<TransactionInDB> transactionsToInsert,
    required List<String> activeModes,
    DateTime? newOpeningDate,
    DateTime? newTrackedSince,
    double initialBalanceChange = 0,
  }) async {
    final batchId = generateUUID();
    final now = DateTime.now();
    final insertedIds = <String>[];
    AccountInDB? updatedAccount;
    final hasNewBalance = initialBalanceChange != 0;

    await _db.transaction(() async {
      final previousAccount = await _getAccount(accountId);

      if (newOpeningDate != null || newTrackedSince != null || hasNewBalance) {
        await (_db.update(
          _db.accounts,
        )..where((a) => a.id.equals(accountId))).write(
          AccountsCompanion(
            date: Value.absentIfNull(newOpeningDate),
            trackedSince: Value.absentIfNull(newTrackedSince),
            iniValue: hasNewBalance
                ? Value(previousAccount.iniValue + initialBalanceChange)
                : const Value.absent(),
          ),
        );
        updatedAccount = await _getAccount(accountId);
      }

      for (final tx in transactionsToInsert) {
        await _db.into(_db.transactions).insert(tx);
        insertedIds.add(tx.id);
      }

      await _db
          .into(_db.statementImportBatches)
          .insert(
            StatementImportBatchInDB(
              id: batchId,
              accountId: accountId,
              createdAt: now,
              mode: jsonEncode(
                updatedAccount == null
                    ? activeModes
                    : {
                        'modes': activeModes,
                        'before': _toJson(
                          previousAccount,
                          withBalance: hasNewBalance,
                        ),
                        'after': _toJson(
                          updatedAccount!,
                          withBalance: hasNewBalance,
                        ),
                      },
              ),
              transactionIds: jsonEncode(insertedIds),
            ),
          );
    });

    _db.markTablesUpdated([
      _db.accounts,
      _db.transactions,
      _db.statementImportBatches,
    ]);

    if (updatedAccount != null) {
      unawaited(FirebaseSyncService.instance.pushAccount(updatedAccount!));
    }
    for (final tx in transactionsToInsert) {
      unawaited(FirebaseSyncService.instance.pushTransaction(tx));
    }

    return batchId;
  }

  /// Deletes the transactions of an import, with their attachments, and leaves
  /// the account as it was before it.
  Future<void> undo(String batchId) async {
    var ids = const <String>[];
    AccountInDB? restoredAccount;

    await _db.transaction(() async {
      final batch = await (_db.select(
        _db.statementImportBatches,
      )..where((t) => t.id.equals(batchId))).getSingleOrNull();

      if (batch == null) {
        debugPrint('StatementBatchesService.undo: batch $batchId not found');
        return;
      }

      ids = decodeTransactionIds(batch);

      await (_db.delete(_db.transactions)..where((t) => t.id.isIn(ids))).go();
      restoredAccount = await _restoreAccount(batch);
      await (_db.delete(
        _db.statementImportBatches,
      )..where((t) => t.id.equals(batchId))).go();
    });

    _db.markTablesUpdated([
      _db.accounts,
      _db.transactions,
      _db.statementImportBatches,
    ]);

    if (restoredAccount != null) {
      unawaited(FirebaseSyncService.instance.pushAccount(restoredAccount!));
    }
    for (final id in ids) {
      unawaited(FirebaseSyncService.instance.deleteTransaction(id));
    }

    await AttachmentsService.instance.cleanUpDeletedOwners();
  }

  /// Returns the account as it was before the import, or null if it does not
  /// have to change
  Future<AccountInDB?> _restoreAccount(StatementImportBatchInDB batch) async {
    final decoded = _decodeMode(batch);
    if (decoded is! Map) return null;

    final account = await _getAccount(batch.accountId);
    final before = decoded['before'];
    final after = decoded['after'];

    if (before is! Map || after is! Map) return null;

    final iniValue = before['iniValue'] as num?;

    if (jsonEncode(after) !=
        jsonEncode(_toJson(account, withBalance: iniValue != null))) {
      // The user has changed it later
      return null;
    }

    final openingDate = DateTime.parse(before['date'] as String);
    final trackedSince = before['trackedSince'] as String?;

    final olderTransactions =
        await (_db.select(_db.transactions)
              ..where(
                (t) =>
                    (t.accountID.equals(account.id) |
                        t.receivingAccountID.equals(account.id)) &
                    t.date.isSmallerThanValue(openingDate) &
                    t.createdAt.isBiggerOrEqualValue(batch.createdAt),
              )
              ..limit(1))
            .get();

    if (olderTransactions.isNotEmpty) {
      // They were added thanks to the new dates, and need them
      return null;
    }

    await (_db.update(
      _db.accounts,
    )..where((a) => a.id.equals(account.id))).write(
      AccountsCompanion(
        date: Value(openingDate),
        trackedSince: Value(
          trackedSince == null ? null : DateTime.parse(trackedSince),
        ),
        iniValue: Value.absentIfNull(iniValue?.toDouble()),
      ),
    );

    return _getAccount(account.id);
  }

  Future<AccountInDB> _getAccount(String id) =>
      (_db.select(_db.accounts)..where((a) => a.id.equals(id))).getSingle();

  static Map<String, Object?> _toJson(
    AccountInDB account, {
    required bool withBalance,
  }) => {
    'date': account.date.toIso8601String(),
    'trackedSince': account.trackedSince?.toIso8601String(),
    if (withBalance) 'iniValue': account.iniValue,
  };

  static Object? _decodeMode(StatementImportBatchInDB batch) {
    try {
      return jsonDecode(batch.mode);
    } on FormatException {
      return null;
    }
  }

  /// The filters that were active in the import
  List<String> decodeModes(StatementImportBatchInDB batch) {
    final decoded = _decodeMode(batch);
    final modes = decoded is Map ? decoded['modes'] : decoded;

    return modes is List ? modes.whereType<String>().toList() : const [];
  }

  /// Emite la lista de batches con `createdAt >= now - 7 días` para la cuenta
  /// indicada, ordenados por fecha descendente (más reciente primero).
  Stream<List<StatementImportBatchInDB>> watchRecentBatches(String accountId) {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return (_db.select(_db.statementImportBatches)
          ..where(
            (t) =>
                t.accountId.equals(accountId) &
                t.createdAt.isBiggerOrEqualValue(cutoff),
          )
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Decodifica la lista de `transactionIds` de un batch, tolerante a datos
  /// corruptos (devuelve lista vacía si falla el decode).
  List<String> decodeTransactionIds(StatementImportBatchInDB batch) {
    try {
      final decoded = jsonDecode(batch.transactionIds);
      if (decoded is List) {
        return decoded.whereType<String>().toList();
      }
    } catch (_) {
      // ignore
    }
    return const <String>[];
  }

  Future<void> purge() async {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final deleted = await (_db.delete(
      _db.statementImportBatches,
    )..where((t) => t.createdAt.isSmallerThanValue(cutoff))).go();
    if (deleted > 0) {
      debugPrint(
        'StatementBatchesService.purge: removed $deleted stale batch(es)',
      );
      _db.markTablesUpdated([_db.statementImportBatches]);
    }
  }
}
