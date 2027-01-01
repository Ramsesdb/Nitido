import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:archive/archive_io.dart';
import 'package:csv/csv.dart';
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:intl/intl.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/shared/key_value_service.dart'
    show onGlobalAppStateRefresh;
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/binance/binance_balance.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// A backup that can not be restored, with a message for the user. It is thrown
/// before (or after recovering) the current data, so nothing is lost. If it can
/// not be recovered, a copy of it is kept and the message says how to use it.
class InvalidBackupException implements Exception {
  const InvalidBackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

class BackupDatabaseService {
  BackupDatabaseService({FirebaseSyncService? sync}) : _sync = sync;

  /// The synchronization of the data, that waits while it is replaced. The one
  /// of the app, unless the tests set another.
  final FirebaseSyncService? _sync;

  static const _databaseInZip = 'database.db';
  static const _attachmentsFolder = 'attachments';

  /// What this phone notifies, and what it sends to the AI and to whom, stays
  /// as it is: a backup can not bring a consent nor a permission
  static const _keptSettings = [
    SettingKey.pendingReminders,
    SettingKey.reviewReminder,
    SettingKey.remindersTime,
    SettingKey.nexusAiEnabled,
    SettingKey.genericLlmParserEnabled,
    SettingKey.aiParsedBanks,
    SettingKey.aiCategorizationEnabled,
    SettingKey.aiChatEnabled,
    SettingKey.aiInsightsEnabled,
    SettingKey.aiBudgetPredictionEnabled,
    SettingKey.activeAiProvider,
  ];

  /// What this phone protects stays protected: a backup can turn it on, but
  /// not off. The value is the protected one
  static const _keptProtections = {
    SettingKey.biometricEnabled: '1',
    SettingKey.hiddenModeEnabled: '1',
    SettingKey.firebaseSyncEnabled: '0',
    // These are on unless turned off: a new phone has them on
    SettingKey.receiptAiEnabled: '0',
    SettingKey.aiVoiceEnabled: '0',
  };

  AppDB db = AppDB.instance;

  File createAndReturnFile({
    required String exportPath,
    required String fileName,
  }) {
    String downloadPath = path.join(exportPath, fileName);

    File downloadFile = File(downloadPath);

    if (!downloadFile.existsSync()) {
      downloadFile.createSync(recursive: true);
    }

    return downloadFile;
  }

  /// Saves a zip with the database and the files attached to its data.
  Future<File> exportDatabaseFile(String exportPath) =>
      _withTempFolder((folder) async {
        // The database file alone may lack the last changes, as SQLite writes
        // them first to another one (the WAL). This puts all in a single file.
        final copy = path.join(folder, _databaseInZip);
        await db.customStatement('VACUUM INTO ?', [copy]);

        final documents = (await getApplicationDocumentsDirectory()).path;
        final attachments = [
          for (final row in await db.select(db.attachments).get())
            ?_attachmentPath(row.localPath),
        ];

        final zip = path.join(folder, 'backup.zip');
        await _createZip(zip, copy, documents, attachments);

        final date = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
        await Directory(exportPath).create(recursive: true);

        return File(zip).copy(path.join(exportPath, 'nitido-$date.zip'));
      });

  /// Calls [action] with a zip of the current data, that is deleted afterwards.
  Future<T> withBackupFile<T>(Future<T> Function(File zip) action) =>
      _withTempFolder(
        (folder) async => action(await exportDatabaseFile(folder)),
      );

  /// What a [zip] made by [exportDatabaseFile] has: its transactions, and how
  /// many of the files attached to its data are not in it. Throws if it could
  /// not be restored.
  Future<({int transactions, int missingFiles})> verifyBackup(File zip) =>
      _withTempFolder((folder) async {
        final files = await _extractZip(zip.path, folder, databaseOnly: true);
        final database = path.join(folder, _databaseInZip);
        await _checkBackup(database);

        return _withDatabaseFile(database, (copy) async {
          final attached = {
            for (final row in copy.select('SELECT localPath FROM attachments'))
              ?_attachmentPath(row['localPath'] as String),
          };
          final count = copy.select('SELECT COUNT(*) FROM transactions');

          return (
            transactions: count.single.values.single as int,
            missingFiles: attached.difference(files).length,
          );
        });
      });

  /// Records that the user has a copy of the current data, for the reminder of
  /// the dashboard.
  Future<void> recordBackupDone() async {
    final count = await TransactionService.instance.countTransactions().first;
    final appData = AppDataService.instance;

    await appData.setItem(
      AppDataKey.lastExportDate,
      DateTime.now().toIso8601String(),
    );
    await appData.setItem(AppDataKey.lastBackupTransactionCount, '$count');
    await appData.setItem(AppDataKey.backupReminderSnoozedUntil, null);
  }

  static Future<void> _createZip(
    String zip,
    String database,
    String documents,
    List<String> attachments,
  ) => Isolate.run(() async {
    final encoder = ZipFileEncoder()..create(zip);
    await encoder.addFile(File(database), _databaseInZip);

    for (final attachment in attachments.toSet()) {
      final file = File(path.joinAll([documents, ...attachment.split('/')]));
      if (!file.existsSync()) continue;

      // They are photos, that can not be compressed more
      await encoder.addFile(file, attachment, ZipFileEncoder.STORE);
    }

    await encoder.close();
  });

  /// The path of an attachment with `/` as separator, or null when it is not
  /// inside of the folder of the attachments.
  static String? _attachmentPath(String localPath) {
    final normalized = path.posix.normalize(localPath.replaceAll(r'\', '/'));

    return path.posix.isWithin(_attachmentsFolder, normalized)
        ? normalized
        : null;
  }

  Future<T> _withTempFolder<T>(Future<T> Function(String folder) action) async {
    final folder = await (await getTemporaryDirectory()).createTemp('backup_');

    try {
      return await action(folder.path);
    } finally {
      // What was done stays done
      try {
        await folder.delete(recursive: true);
      } on FileSystemException catch (e) {
        Logger.printDebug('Can not delete a temporary folder: $e');
      }
    }
  }

  static const csvDateFormat = 'dd/MM/yyyy HH:mm';
  static const csvTagSeparator = '|';

  static const csvHeaders = [
    'Fecha',
    'Donante / Nota',
    'Categoría',
    'Tipo',
    'Monto',
    'Moneda',
    'Cuenta',
    'Título',
    'Estado',
    'Etiquetas',
    'ID',
  ];

  static const csvTypes = {
    TransactionType.income: 'Ingreso',
    TransactionType.expense: 'Gasto',
    TransactionType.transfer: 'Transferencia',
  };

  static const csvStatuses = {
    TransactionStatus.voided: 'Anulada',
    TransactionStatus.pending: 'Pendiente',
    TransactionStatus.reconciled: 'Conciliada',
    TransactionStatus.unreconciled: 'Sin conciliar',
  };

  /// The next payment of a recurrent transaction, that is not in the balance
  static const csvRecurrentStatus = 'Recurrente';

  String createCsvFromTransactions(List<MoneyTransaction> data) {
    // UTF-8 BOM for Excel compatibility with accented chars
    const bom = '\uFEFF';

    final rows = <List<String>>[csvHeaders];

    final dateFormatter = DateFormat(csvDateFormat);

    for (final tx in data) {
      final categoryName = tx.category?.name ?? '';
      final parentCategoryName = tx.category?.parentCategory?.name;
      final fullCategory = parentCategoryName != null
          ? '$parentCategoryName > $categoryName'
          : categoryName;

      void addRow(Account account, double value) => rows.add([
        dateFormatter.format(tx.date),
        tx.notes ?? '',
        fullCategory,
        csvTypes[tx.type]!,
        value.toStringAsFixed(max(2, account.currency.decimalPlaces)),
        account.currencyId,
        account.name,
        tx.title ?? '',
        tx.recurrentInfo.isRecurrent
            ? csvRecurrentStatus
            : csvStatuses[tx.status] ?? '',
        tx.tags.map((tag) => tag.name).join(csvTagSeparator),
        tx.id,
      ]);

      // One row for each account, so the sum of the rows of an account is what
      // its transactions add to the balance
      if (tx.isTransfer) {
        addRow(tx.account, -tx.value);
        addRow(tx.receivingAccount!, tx.valueInDestiny ?? tx.value);
      } else {
        addRow(tx.account, tx.value);
      }
    }

    // Use semicolon separator for Latin American Excel locales
    return bom + const ListToCsvConverter(fieldDelimiter: ';').convert(rows);
  }

  Future<File> exportSpreadsheet(
    String exportPath,
    List<MoneyTransaction> data,
  ) async {
    final csvData = createCsvFromTransactions(data);

    final file = createAndReturnFile(
      exportPath: exportPath,
      fileName:
          "nitido_Report_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv",
    );

    return file.writeAsString(
      csvData,
      mode: FileMode.writeOnly,
      encoding: const Utf8Codec(),
    );
  }

  /// Asks for a backup and restores it. Returns false if no file is selected,
  /// and null if it may lack the last changes and [confirmIncomplete] says not
  /// to restore it.
  Future<bool?> importDatabase({Future<bool> Function()? confirmIncomplete}) =>
      // From before the picker: coming back from it collects from the mailbox
      AiMailbox.instance.withoutCollecting(
        () => _importDatabase(confirmIncomplete),
      );

  Future<bool?> _importDatabase(
    Future<bool> Function()? confirmIncomplete,
  ) async {
    final result = await FilePicker.platform.pickFiles(
      type: Platform.isWindows ? FileType.custom : FileType.any,
      allowedExtensions: Platform.isWindows ? ['zip', 'db'] : null,
      allowMultiple: false,
    );
    if (result == null) return false;

    final selected = result.files.single.path!;

    // The previous versions exported the database file alone, without the last
    // changes that SQLite had not moved into it yet
    if (confirmIncomplete != null && await _isWal(selected)) {
      await _checkBackup(selected);
      if (!await confirmIncomplete()) return null;
    }

    final autoBackup = AutoBackupService.instance;

    // No automatic copies while the data is being replaced
    await autoBackup.withoutBackups(() async {
      final wasEnabled = autoBackup.isEnabled;

      final bool hadAutoBackups;
      try {
        hadAutoBackups = await _withTempFolder((folder) async {
          if (!await _isZip(selected)) {
            return _restore(selected, folder: folder, isBackup: true);
          }

          try {
            await _extractZip(selected, folder);
          } on FileSystemException {
            rethrow; // There is no space left, for example
          } catch (e) {
            Logger.printDebug('Invalid zip: $e');
            throw InvalidBackupException(t.backup.import.invalid_file);
          }

          return _restore(
            path.join(folder, _databaseInZip),
            folder: folder,
            attachmentsFolder: folder,
            isBackup: true,
          );
        });
      } on FileSystemException catch (e, stack) {
        Logger.recordError(e, stack, reason: 'Restoring a backup failed');
        throw InvalidBackupException(t.backup.import.storage_failed);
      }

      autoBackup.resetAfterRestore(wereOn: wasEnabled || hadAutoBackups);

      // The data is already restored: a failure here must not say otherwise
      try {
        // The restored file is a copy that the user has
        await recordBackupDone();
      } catch (e, stack) {
        Logger.recordError(e, stack, reason: 'After restoring a backup');
      }
    });

    return true;
  }

  /// A restore cut in the middle, because the app was closed, leaves the data of
  /// before in a complete copy. If the new data got in, the copy is kept to undo
  /// it, as the one of any restore; if not, the one of the restore before stays.
  /// Call it before the database is used.
  static Future<void> recoverInterruptedRestore() async {
    var isOutdated = false;
    var isRead = false;
    try {
      final db = AppDB.instance;
      final dbPath = await db.databasePath;
      if (!await File(dbPath).exists()) return;

      final (unfinished, version) = await _retryWhileLocked(
        () => _withDatabaseFile(
          dbPath,
          (database) async => (
            _readAppData(database, AppDataKey.unfinishedRestore),
            _readAppData(database, AppDataKey.dbVersion),
          ),
        ),
      );
      isOutdated = unfinished == '1';
      isRead = true;

      await _placeCopy(db, isNewDataIn: unfinished != null);
      if (unfinished == null) return;

      // Opening the database runs the pending migrations, that note down as
      // changed what is as old as the rest
      if (isOutdated && int.parse(version!) < db.schemaVersion) {
        await db.customSelect('SELECT 1').get();
      }

      await _withDatabaseFile(dbPath, (database) async {
        if (isOutdated) database.execute('DELETE FROM syncPending');
        database.execute('DELETE FROM appData WHERE appDataKey = ?', [
          AppDataKey.unfinishedRestore.name,
        ]);
      });
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Recovering a restore');
      // Going on, what is old could be uploaded over the cloud. The app does
      // not start, and trying again recovers it. With the database locked, we
      // do not know if it is old
      if (isOutdated || (!isRead && _isLocked(e))) rethrow;
    }
  }

  static bool _isLocked(Object error) =>
      error is sqlite.SqliteException && error.resultCode == 5;

  /// Not all the builds of SQLite wait for the `busy_timeout`, so this keeps
  /// trying for the same time.
  static Future<T> _retryWhileLocked<T>(Future<T> Function() action) async {
    final waited = Stopwatch()..start();
    while (true) {
      try {
        return await action();
      } catch (e) {
        if (waited.elapsed.inSeconds >= 5 || !_isLocked(e)) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
  }

  /// Puts in its place the copy of the data of before that a restore left: it
  /// is kept to undo it if the new data got in, and is not needed if not.
  static Future<void> _placeCopy(AppDB db, {required bool isNewDataIn}) async {
    final copy = File(await db.completeRestoreCopyPath);
    if (!await copy.exists()) return;
    if (!isNewDataIn) {
      await copy.delete();
      return;
    }
    await copy.rename(await db.preRestoreBackupPath);
  }

  /// [copy] is all that is left of the data of before a restore that could not
  /// go back. The first one goes apart, where no other restore takes its place:
  /// only bringing it back removes it. So the one to undo is always newer.
  Future<void> _keepApart(File copy) async {
    final previous = File(await db.preRestoreBackupPath);
    final kept = File(await db.keptRestoreCopyPath);
    if (await kept.exists()) {
      await copy.rename(previous.path);
    } else {
      await copy.rename(kept.path);
      // The one of the restore before is older than this one
      if (await previous.exists()) await previous.delete();
    }
  }

  /// Ends a restore that could not be finished, before the current data is
  /// copied: the copy would take the place of the one that it left.
  Future<void> _finishLastRestore() async {
    final String? mark;
    try {
      mark = await _withDatabaseFile(
        await db.databasePath,
        (database) async =>
            _readAppData(database, AppDataKey.unfinishedRestore),
      );
    } on sqlite.SqliteException catch (e) {
      // A damaged database is the one that needs a restore the most
      Logger.printDebug('Can not read if a restore is unfinished: $e');
      return;
    }

    await _placeCopy(db, isNewDataIn: mark != null);
    // The next start would take the next copy for the one of this restore
    if (mark != null) await _endRestore();
  }

  /// The data as it was before the last restore, if there was any.
  Future<File?> getPreviousDatabase() async {
    for (final filePath in [
      await db.preRestoreBackupPath,
      await db.keptRestoreCopyPath,
    ]) {
      final file = File(filePath);
      if (await file.exists()) return file;
    }

    return null;
  }

  /// The data of before a restore that could not go back, when it is not the one
  /// that [getPreviousDatabase] gives.
  Future<File?> getFailedRestoreDatabase() async {
    final kept = File(await db.keptRestoreCopyPath);
    final isApart =
        await kept.exists() &&
        await File(await db.preRestoreBackupPath).exists();
    return isApart ? kept : null;
  }

  /// The `localPath` of the files that bringing back a copy would need.
  Future<Set<String>> getPreviousAttachmentPaths() async {
    final paths = <String>{};

    for (final filePath in [
      await db.keptRestoreCopyPath,
      // Of a restore that could not put it in its place yet
      await db.completeRestoreCopyPath,
      await db.preRestoreBackupPath,
    ]) {
      if (!await File(filePath).exists()) continue;

      await _withDatabaseFile(filePath, (database) async {
        for (final row in database.select(
          'SELECT localPath FROM attachments',
        )) {
          paths.add(row['localPath'] as String);
        }
      });
    }

    return paths;
  }

  /// Goes back to the data that the user had before the last restore. The
  /// current one is kept instead, so this can be undone in the same way.
  Future<void> undoLastRestore() => AiMailbox.instance.withoutCollecting(
    () => _bringBack(getPreviousDatabase),
  );

  /// The same, with the data of [getFailedRestoreDatabase].
  Future<void> recoverFailedRestore() => AiMailbox.instance.withoutCollecting(
    () => _bringBack(getFailedRestoreDatabase),
  );

  Future<void> _bringBack(Future<File?> Function() find) =>
      AutoBackupService.instance.withoutBackups(
        () => _withTempFolder((folder) async {
          final File copy;
          final bool isKept;
          try {
            // It may have left the data of before out of its place
            await _finishLastRestore();
            final previous = (await find())!;
            isKept = previous.path == await db.keptRestoreCopyPath;
            copy = await previous.copy(path.join(folder, _databaseInZip));
          } catch (e, stack) {
            Logger.recordError(e, stack, reason: 'Reading the data of before');
            throw InvalidBackupException(t.backup.import.storage_failed);
          }

          // The copies that the user turned on after restoring stay on
          final autoBackup = AutoBackupService.instance;
          final location = autoBackup.isEnabled ? autoBackup.folder : null;

          await _restore(copy.path, folder: folder, bringsBackKept: isKept);

          if (location != null) await autoBackup.keepOn(location);
        }),
      );

  static Future<bool> _isZip(String filePath) async {
    final start = await File(filePath).openRead(0, 4).expand((e) => e).toList();
    return String.fromCharCodes(start) == 'PK\x03\x04';
  }

  /// Whether the database is written through a WAL, so its file alone may lack
  /// the last changes. The copies that this version makes are not.
  static Future<bool> _isWal(String filePath) async {
    if (await _isZip(filePath)) return false;

    // The write and read versions of the header of SQLite: 2 is WAL
    return File(filePath).openRead(18, 20).expand((e) => e).contains(2);
  }

  /// Extracts the database and the attachments to [folder], ignoring anything
  /// else that the zip has. Returns the attachments that the zip has.
  static Future<Set<String>> _extractZip(
    String zip,
    String folder, {
    bool databaseOnly = false,
  }) => Isolate.run(() async {
    final input = InputFileStream(zip);

    try {
      final entries = ZipDecoder().decodeBuffer(input).files;
      if (!entries.any((entry) => entry.name == _databaseInZip)) {
        throw const FormatException('The zip has no database');
      }

      final attachments = <String>{};
      for (final entry in entries) {
        final name = entry.name == _databaseInZip
            ? _databaseInZip
            : _attachmentPath(entry.name);
        if (name == null || !entry.isFile || entry.isSymbolicLink) continue;
        if (name != _databaseInZip) {
          attachments.add(name);
          if (databaseOnly) continue;
        }

        final content = entry.content as List<int>;
        if (getCrc32(content) != entry.crc32) {
          throw FormatException('Damaged file in the zip', name);
        }

        final file = File(path.joinAll([folder, ...name.split('/')]));
        await file.parent.create(recursive: true);
        await file.writeAsBytes(content);
        entry.clear();
      }

      return attachments;
    } finally {
      await input.close();
    }
  });

  /// Replaces the current database with the one of [selectedPath]. With
  /// [isBackup] its changes that were not uploaded are forgotten if they are
  /// older than the cloud. Undoing keeps them. [bringsBackKept] says that it is
  /// the data kept apart, that is not needed anymore once it is in.
  Future<bool> _restore(
    String selectedPath, {
    required String folder,
    String? attachmentsFolder,
    bool isBackup = false,
    bool bringsBackKept = false,
  }) async {
    await _checkBackup(selectedPath);

    // It is replaced from another connection, under the one of the app. Until
    // the new data is ready nothing else reads or writes: a transaction open
    // meanwhile could not write anymore, and what was written could be lost or
    // land in a schema that is not migrated yet. A synchronization that had
    // already started ends first
    final sync = _sync ?? FirebaseSyncService.instance;
    final hadAutoBackups = await sync.withoutSyncing(() async {
      try {
        return await db.exclusively(
          () => _replaceData(
            selectedPath,
            folder: folder,
            attachmentsFolder: attachmentsFolder,
            backupSync: isBackup ? sync : null,
            bringsBackKept: bringsBackKept,
          ),
        );
      } finally {
        // What was written meanwhile is saved now, after the settings were
        // loaded. And the screens can read again
        await _reloadCachedState();
        db.markTablesUpdated(db.allTables);
      }
    });

    onGlobalAppStateRefresh?.call();
    return hadAutoBackups;
  }

  /// Only inside of [AppDB.exclusively]. Do not read with a `watch` here: one
  /// that a screen already has gives the old data, or never ends. Returns
  /// whether the restored data had the automatic copies on.
  Future<bool> _replaceData(
    String selectedPath, {
    required String folder,
    String? attachmentsFolder,
    required FirebaseSyncService? backupSync,
    required bool bringsBackKept,
  }) async {
    final dbPath = await db.databasePath;

    // A restore that could not go back may have left the data without migrating.
    // Its copy is for this restore: it does not take the place of another one
    final version = int.tryParse(appStateData[AppDataKey.dbVersion] ?? '');
    final isHalfMigrated = version != null && version < db.schemaVersion;

    // Keep a copy of the current database, in case we have to go back to it. It
    // does not replace the one of the last restore until this one succeeds.
    var previous = File('${await db.preRestoreBackupPath}.tmp');
    try {
      await _finishLastRestore();
      if (await previous.exists()) await previous.delete();
      await previous.create();
      // Page by page and not with a `VACUUM INTO`, that fails if the current
      // database is damaged: that is when a backup is needed the most.
      await replaceDatabase(previous.path, dbPath);
      // Complete: if the app is closed from now on, the next start keeps it
      if (!isHalfMigrated) {
        previous = await previous.rename(await db.completeRestoreCopyPath);
      }
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Copying the current data failed');
      if (await previous.exists()) await previous.delete();

      throw InvalidBackupException(t.backup.import.copy_failed);
    }

    // Read before replacing the data: these are the ones of this phone. Also
    // whether it synchronizes, or would if it was not for a restore
    final wantsSync =
        appStateSettings[SettingKey.firebaseSyncEnabled] != '0' ||
        appStateData[AppDataKey.syncOffByRestore] == '1';
    final kept = {
      for (final key in _keptSettings) key: appStateSettings[key],
      for (final MapEntry(:key, :value) in _keptProtections.entries)
        // Undoing brings back the synchronization that a restore turned off,
        // not the one that the user did, also by deleting the cloud
        if (appStateSettings[key] == value &&
            (backupSync != null ||
                key != SettingKey.firebaseSyncEnabled ||
                !wantsSync))
          key: value,
    };

    var isCopied = false;
    var isOutdated = false;
    var hadAutoBackups = false;
    try {
      // The new data is made ready apart and gets in all at once, so closing
      // the app does not leave it without what this phone keeps
      final restored = await File(path.join(folder, 'restored.db')).create();
      await replaceDatabase(restored.path, selectedPath);
      (:isOutdated, :hadAutoBackups) = await _prepare(
        restored.path,
        kept,
        backupSync,
        wantsSync: wantsSync,
      );
      // Before the data gets in, that may be all that the next start has
      if (attachmentsFolder != null) {
        await _restoreAttachments(attachmentsFolder, restored.path);
      }

      db.dataGeneration++;
      await replaceDatabase(dbPath, restored.path);
      isCopied = true;

      await AppDataService.instance.initializeGlobalStateMap();
      final dbVersion = int.parse(appStateData[AppDataKey.dbVersion]!);

      if (dbVersion < db.schemaVersion) {
        await db.migrateDB(dbVersion, db.schemaVersion);
        if (isOutdated) {
          // The migrations note down as changed what is as old as the rest
          await db.customStatement('DELETE FROM syncPending');
          // Nothing else to forget: what is noted down from now on is new
          await db.customStatement(
            "UPDATE appData SET appDataValue = '0' WHERE appDataKey = ?",
            [AppDataKey.unfinishedRestore.name],
          );
        }
      }
      // The versions of before the schema 30 kept no date of the balance
      if (backupSync != null && dbVersion < 30) {
        await BinanceBalance(db).adoptOldBalance(fromOldBackup: true);
      }
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Restoring a backup failed');

      // Reset the DB as it was. A copy that fails does not change it
      if (isCopied) {
        try {
          await replaceDatabase(dbPath, previous.path);
        } catch (e, stack) {
          Logger.recordError(e, stack, reason: 'Going back failed too');
          try {
            // It may be all that is left of the data: "undo" brings it back
            if (!isHalfMigrated) await _keepApart(previous);
            // The app goes on: the next start must not forget what changes now
            await db.transaction(() async {
              if (isOutdated) {
                await db.customStatement('DELETE FROM syncPending');
              }
              await _endRestore();
            });
          } catch (e, stack) {
            // The next start or restore tries again
            Logger.recordError(e, stack, reason: 'Keeping the data of before');
          }
          throw InvalidBackupException(t.backup.import.rollback_failed);
        }
      }
      await previous.delete();

      throw InvalidBackupException(
        _isStorageError(e)
            ? t.backup.import.storage_failed
            : t.backup.import.invalid_file,
      );
    }

    // The data is in: a failure from now on must not say otherwise
    try {
      // The data that was kept apart is back: the one that it replaced is what
      // can be brought back now
      if (bringsBackKept) await File(await db.keptRestoreCopyPath).delete();
      // The data without migrating is still better than no copy to undo
      if (isHalfMigrated && await getPreviousDatabase() == null) {
        await previous.rename(await db.preRestoreBackupPath);
      }
      await _placeCopy(db, isNewDataIn: true);
      await _endRestore();
    } catch (e, stack) {
      // The next start or restore ends it
      Logger.recordError(e, stack, reason: 'Finishing a restore');
    }

    return hadAutoBackups;
  }

  Future<void> _endRestore() => db.customStatement(
    'DELETE FROM appData WHERE appDataKey = ?',
    [AppDataKey.unfinishedRestore.name],
  );

  /// Gets ready the database of [filePath], that is going to replace the current
  /// one, so nothing of this is left to do if the app is closed once it is in.
  /// It writes the [kept] settings and [AppDataKey.unfinishedRestore]. With
  /// [backupSync] it is a backup: the automatic copies are off and, if it is
  /// older than what was synchronized, its changes that were not uploaded are
  /// forgotten, as a download would send them over the cloud.
  Future<({bool isOutdated, bool hadAutoBackups})> _prepare(
    String filePath,
    Map<SettingKey, String?> kept,
    FirebaseSyncService? backupSync, {
    required bool wantsSync,
  }) => _withDatabaseFile(filePath, (database) async {
    // The exports of the previous versions may lack it, and then drift takes
    // the database for a new one and fills it again
    if (database.userVersion == 0) {
      database.userVersion = int.parse(
        _readAppData(database, AppDataKey.dbVersion)!,
      );
    }

    String? setting(SettingKey key) =>
        database.select(
              'SELECT settingValue FROM userSettings WHERE settingKey = ?',
              [key.name],
            ).singleOrNull?['settingValue']
            as String?;

    // As `setItem`: what does not change is not noted down to be uploaded
    void set(SettingKey key, String? value) {
      if (setting(key) == value) return;

      database.execute(
        'INSERT OR REPLACE INTO userSettings (settingKey, settingValue) '
        'VALUES (?, ?)',
        [key.name, value],
      );
    }

    void setAppData(AppDataKey key, String? value) => database.execute(
      'INSERT OR REPLACE INTO appData (appDataKey, appDataValue) VALUES (?, ?)',
      [key.name, value],
    );

    kept.forEach(set);

    var hadAutoBackups = false;
    if (backupSync != null) {
      // The folder and its permission are of this phone, not of the restored
      // data: the user has to select them again. And the copies that it knows
      // about must never be rotated away by the ones saved from now on
      hadAutoBackups = setting(SettingKey.autoBackupEnabled) == '1';
      set(SettingKey.autoBackupEnabled, '0');
      set(SettingKey.autoBackupFolder, null);
      for (final key in [
        AppDataKey.autoBackupSavedCopies,
        AppDataKey.autoBackupCompleteCopy,
        AppDataKey.autoBackupLastDate,
        AppDataKey.autoBackupLastError,
      ]) {
        setAppData(key, null);
      }
    }

    // The next synchronization compares everything: the cloud may lack what the
    // data says that it has, if it was deleted
    database.execute(
      "UPDATE appData SET appDataValue = '{}' WHERE appDataKey = ?",
      [AppDataKey.syncCursors.name],
    );
    setAppData(
      AppDataKey.syncOffByRestore,
      wantsSync && setting(SettingKey.firebaseSyncEnabled) == '0' ? '1' : null,
    );

    final isOutdated =
        backupSync != null &&
        await backupSync.isFromBackup(
          _readAppData(database, AppDataKey.syncSerial),
        );
    // The databases of the previous versions have nothing to forget
    final hasPending = database
        .select("SELECT 1 FROM sqlite_master WHERE name = 'syncPending'")
        .isNotEmpty;
    if (isOutdated && hasPending) database.execute('DELETE FROM syncPending');

    // Only the migrations can note down something to forget from now on
    final isToMigrate =
        int.parse(_readAppData(database, AppDataKey.dbVersion)!) <
        db.schemaVersion;
    setAppData(
      AppDataKey.unfinishedRestore,
      isOutdated && isToMigrate ? '1' : '0',
    );

    return (isOutdated: isOutdated, hadAutoBackups: hadAutoBackups);
  });

  /// Whether the phone could not read or write, which says nothing about the
  /// file that is restored.
  static bool _isStorageError(Object error) {
    final cause = error is DriftRemoteException ? error.remoteCause : error;

    return cause is FileSystemException ||
        // Of SQLite: a failed read or write, no space left, can not open
        cause is sqlite.SqliteException &&
            const {10, 13, 14}.contains(cause.resultCode);
  }

  static String? _readAppData(sqlite.Database database, AppDataKey key) =>
      database.select('SELECT appDataValue FROM appData WHERE appDataKey = ?', [
            key.name,
          ]).singleOrNull?['appDataValue']
          as String?;

  /// Throws if the file is not a database that this version can read. This has
  /// to be known before changing anything.
  Future<void> _checkBackup(String filePath) async {
    final int? version;

    try {
      version = await _withDatabaseFile(filePath, (database) async {
        final check = database.select('PRAGMA quick_check(1)');
        if (check.single.values.single != 'ok') return null;

        return int.tryParse(_readAppData(database, AppDataKey.dbVersion) ?? '');
      });
    } on sqlite.SqliteException catch (e) {
      Logger.printDebug('Invalid backup: $e');
      throw InvalidBackupException(
        _isStorageError(e)
            ? t.backup.import.storage_failed
            : t.backup.import.invalid_file,
      );
    }

    if (version == null) {
      throw InvalidBackupException(t.backup.import.invalid_file);
    }
    if (version > db.schemaVersion) {
      throw InvalidBackupException(t.backup.import.newer_version);
    }
  }

  /// Copies the files that the database of [databasePath] uses. The ones that
  /// are already in the device are the same, as their names are unique.
  Future<void> _restoreAttachments(String folder, String databasePath) async {
    final documents = (await getApplicationDocumentsDirectory()).path;
    final rows = await _withDatabaseFile(databasePath, (database) async {
      // The databases of the previous versions have none
      final hasTable = database
          .select("SELECT 1 FROM sqlite_master WHERE name = 'attachments'")
          .isNotEmpty;

      return [
        if (hasTable)
          ...database.select('SELECT localPath, sizeBytes FROM attachments'),
      ];
    });

    for (final row in rows) {
      final attachment = _attachmentPath(row['localPath'] as String);
      if (attachment == null) continue;

      final source = File(path.joinAll([folder, ...attachment.split('/')]));
      final target = File(path.joinAll([documents, ...attachment.split('/')]));
      if (!await source.exists()) continue;
      if (await target.exists() && await target.length() == row['sizeBytes']) {
        continue;
      }

      await target.parent.create(recursive: true);
      await source.copy(target.path);
    }
  }

  /// Copies the data of the database of [newPath] into the one of [dbPath].
  @visibleForTesting
  Future<void> replaceDatabase(String dbPath, String newPath) =>
      _withDatabaseFile(
        newPath,
        (selected) =>
            _withDatabaseFile(dbPath, (current) => _copy(selected, current)),
      );

  /// Replaces the content of [to] with the content of [from].
  ///
  /// This goes through SQLite instead of overwriting the file: the app keeps
  /// the database open, and with the file replaced under it, it would keep
  /// reading (and writing back) pages of the old one.
  Future<void> _copy(sqlite.Database from, sqlite.Database to) =>
      from.backup(to, nPage: -1).drain<void>();

  static Future<T> _withDatabaseFile<T>(
    String filePath,
    Future<T> Function(sqlite.Database database) action,
  ) async {
    final database = sqlite.sqlite3.open(
      filePath,
      mode: sqlite.OpenMode.readWrite,
    );

    try {
      database.execute('PRAGMA busy_timeout = 5000;');
      return await action(database);
    } finally {
      database.dispose();
    }
  }

  /// Reloads the in-memory settings and app data, which otherwise would still
  /// belong to the replaced database.
  Future<void> _reloadCachedState() async {
    await UserSettingService.instance.initializeGlobalStateMap();
    await AppDataService.instance.initializeGlobalStateMap();
  }

  Future<File?> readFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      return File(result.files.single.path!);
    }

    return null;
  }

  /// Reads a text file as UTF-8, falling back to Latin-1: Excel for Windows and
  /// many banks do not export in UTF-8.
  Future<String> readTextFile(File file) async {
    final bytes = await file.readAsBytes();

    try {
      return utf8.decode(bytes);
    } on FormatException {
      return latin1.decode(bytes);
    }
  }

  /// Reads the rows of a CSV with any of the usual separators and line breaks.
  /// All of them have the columns of the first one, and none is empty.
  /// The cells are always text, to not lose the leading zeros of a reference.
  ///
  /// Throws a [FormatException] if a row has more columns than the first one, as
  /// the amount `-1,234.56` without quotes would be read as -1.
  Future<List<List<String>>> processCsv(String csvData) async {
    final text = (csvData.startsWith('\uFEFF') ? csvData.substring(1) : csvData)
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');

    final delimiter = _detectDelimiter(text);

    // `allowInvalid` would hide the rows after a quote that is not closed
    final rows =
        CsvToListConverter(
            fieldDelimiter: delimiter,
            eol: '\n',
            shouldParseNumbers: false,
            allowInvalid: false,
          ).convert<String>(text)
          ..removeWhere((row) => row.every((cell) => cell.trim().isEmpty));

    final columns = rows.firstOrNull?.length ?? 0;

    for (final (index, row) in rows.indexed) {
      final extra = row.skip(columns);

      // Some banks end the lines with a separator. That is not safe to ignore
      // when it is a comma: `-1,234.56,` also has a last column without text.
      if (extra.any((cell) => cell.trim().isNotEmpty) ||
          extra.isNotEmpty && delimiter == ',') {
        throw FormatException(
          t.backup.import.manual_import.errors.columns(row: index + 1),
        );
      }
    }

    return [
      for (final row in rows)
        [
          ...row.take(columns),
          ...List.filled(max(0, columns - row.length), ''),
        ],
    ];
  }

  /// The most repeated delimiter of the first line, ignoring quoted text.
  ///
  /// `FirstOccurrenceSettingsDetector` is not used on purpose: it also guesses
  /// the quote character, and takes the apostrophe of "McDonald's" as one.
  String _detectDelimiter(String csv) {
    final counts = {',': 0, ';': 0, '\t': 0, '|': 0};
    var quoted = false;

    for (var i = 0; i < csv.length; i++) {
      final char = csv[i];
      if (char == '"') quoted = !quoted;
      if (quoted) continue;
      if (char == '\n') break;
      if (counts.containsKey(char)) counts[char] = counts[char]! + 1;
    }

    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }
}
