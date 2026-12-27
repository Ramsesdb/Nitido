import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';
import '../../../support/memory_cloud.dart';

/// Can not copy the previous data back, as if the phone had no space left.
class _NoWayBack extends BackupDatabaseService {
  @override
  Future<void> replaceDatabase(String dbPath, String newPath) {
    if (newPath.endsWith('.complete')) {
      throw const FileSystemException('No space');
    }
    return super.replaceDatabase(dbPath, newPath);
  }
}

/// Can not write in the database of the app anymore.
class _FullPhone extends BackupDatabaseService {
  @override
  Future<void> replaceDatabase(String dbPath, String newPath) async {
    if (dbPath == await db.databasePath) {
      throw const FileSystemException('No space');
    }
    return super.replaceDatabase(dbPath, newPath);
  }
}

/// Nothing else can be written once the data got in: the phone filled up then.
class _FullAfterSwap extends BackupDatabaseService {
  _FullAfterSwap({super.sync});

  Database? locked;

  @override
  Future<void> replaceDatabase(String dbPath, String newPath) async {
    // Going back: the backup of SQLite would wait for the lock forever
    if (newPath.endsWith('.complete')) {
      throw const FileSystemException('No space');
    }
    await super.replaceDatabase(dbPath, newPath);
    if (newPath.endsWith('restored.db')) {
      locked = sqlite3.open(dbPath)..execute('BEGIN IMMEDIATE');
    }
  }

  void freeSpace() => locked!
    ..execute('ROLLBACK')
    ..dispose();
}

/// The data of before a restore can be brought back, whatever fails.
void main() {
  useAppDatabase();

  late String folder;

  setUp(() async {
    folder = (await getApplicationDocumentsDirectory()).path;
    for (final suffix in ['', '.tmp', '.complete', '.kept']) {
      final copy = File('${await db.preRestoreBackupPath}$suffix');
      if (await copy.exists()) await copy.delete();
    }
    await db.customStatement('DELETE FROM attachments');
    await db.customStatement(
      "DELETE FROM appData WHERE appDataKey = 'unfinishedRestore'",
    );
  });

  Future<List<String>> accounts() async => [
    for (final account in await db.select(db.accounts).get()) account.id,
  ];

  /// As a disk that fails to rename the copy to its final name. Returns how to
  /// let it go.
  Future<Future<void> Function()> blockRename() async {
    final blocker = Directory(await db.preRestoreBackupPath);
    await Directory('${blocker.path}/x').create(recursive: true);
    Future<void> release() async {
      if (await blocker.exists()) await blocker.delete(recursive: true);
    }

    addTearDown(release);
    return release;
  }

  Future<void> addReceipt(String localPath, String transaction) async {
    await File('$folder/$localPath').create(recursive: true);
    await File('$folder/$localPath').writeAsBytes([1, 2, 3]);
    await db.customStatement(
      'INSERT INTO attachments (id, ownerType, ownerId, localPath, mimeType, '
      "sizeBytes, createdAt) VALUES ('r', 'transaction', '$transaction', "
      "'$localPath', 'image/jpeg', 3, '2024-01-01T00:00:00.000')",
    );
  }

  /// A backup of the current data.
  Future<String> backUp(String name) async {
    final file = File('$folder/$name');
    if (await file.exists()) await file.delete();
    await db.customStatement('VACUUM INTO ?', [file.path]);
    return file.path;
  }

  Future<void> replaceAccount(String id) async {
    await db.customStatement('DELETE FROM accounts');
    await addAccount(id);
  }

  /// A backup that passes the checks, but that can not be migrated.
  Future<String> brokenBackup() async {
    final broken = await backUp('broken.db');
    sqlite3.open(broken)
      ..execute(
        "UPDATE appData SET appDataValue = '20' WHERE appDataKey = 'dbVersion'",
      )
      ..dispose();
    return broken;
  }

  /// Restores [broken], which fails, and going back fails too.
  Future<void> failWithNoWayBack(String broken) async {
    selectFile(broken);
    await expectLater(
      _NoWayBack().importDatabase(),
      throwsA(
        isA<InvalidBackupException>().having(
          (error) => error.message,
          'message',
          t.backup.import.rollback_failed,
        ),
      ),
    );
  }

  test('no restore takes the place of the data of before one that could not go '
      'back', () async {
    await addAccount('backup');
    final good = await backUp('good.db');
    final broken = await brokenBackup();
    await replaceAccount('mine');

    await failWithNoWayBack(broken);
    // The user insists, also after the next start, and then with one that works
    await failWithNoWayBack(broken);
    await BackupDatabaseService.recoverInterruptedRestore();
    selectFile(good);
    expect(await BackupDatabaseService().importDatabase(), isTrue);
    expect(await accounts(), ['backup']);

    await BackupDatabaseService().undoLastRestore();
    expect(await accounts(), ['mine']);
  });

  test('undoing after a restore that could not go back brings the data of '
      'before, and it is no longer kept apart', () async {
    await addAccount('backup');
    final good = await backUp('good.db');
    final broken = await brokenBackup();
    await replaceAccount('mine');
    await addTransaction('coffee', -2, account: 'mine');
    const receipt = 'attachments/transaction/coffee/r.jpg';
    await addReceipt(receipt, 'coffee');
    await failWithNoWayBack(broken);

    // The cleanup keeps what the data kept apart needs
    await AttachmentsService.instance.purgeOrphans();
    expect(File('$folder/$receipt').existsSync(), isTrue);

    await BackupDatabaseService().undoLastRestore();
    expect(await accounts(), ['mine']);

    // The next restore is undone as any other
    await addAccount('later');
    selectFile(good);
    expect(await BackupDatabaseService().importDatabase(), isTrue);
    await BackupDatabaseService().undoLastRestore();
    expect(await accounts(), ['mine', 'later']);
  });

  test('the data of before survives a restore that could not put its copy in '
      'place', () async {
    await addAccount('backup');
    final backup = await backUp('backup.db');
    await replaceAccount('mine');
    final release = await blockRename();

    selectFile(backup);
    // The data got in, so it is not an error
    expect(await BackupDatabaseService().importDatabase(), isTrue);
    await release();

    // The next restore fails
    selectFile(backup);
    await expectLater(
      _FullPhone().importDatabase(),
      throwsA(isA<InvalidBackupException>()),
    );

    await BackupDatabaseService().undoLastRestore();
    expect(await accounts(), ['mine']);
  });

  test('undoing gives back the receipt of a movement deleted after the '
      'restore', () async {
    const receipt = 'attachments/transaction/coffee/r.jpg';
    await addAccount('mine');
    await addTransaction('coffee', -2, account: 'mine');
    await addReceipt(receipt, 'coffee');
    selectFile(await backUp('backup.db'));
    expect(await BackupDatabaseService().importDatabase(), isTrue);

    // The user tries the restored data, and then goes back
    await TransactionService.instance.deleteTransaction('coffee');
    await BackupDatabaseService().undoLastRestore();

    final rows = await db
        .customSelect("SELECT id FROM attachments WHERE ownerId = 'coffee'")
        .get();
    expect(rows, hasLength(1));
    expect(File('$folder/$receipt').existsSync(), isTrue);
  });

  /// A device with a backup that is older than its cloud.
  Future<(Device, String)> olderBackup() async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final device = await Device.main(MemoryCloud());
    await device.addAccount('account');
    await device.addTransaction('coffee', -2, 'account');
    expect((await device.sync.syncNow()).status, SyncStatus.done);
    final backup = await backUp('backup.db');
    // The cloud goes on, so the backup is an older one
    await device.addTransaction('lunch', -9, 'account');
    expect((await device.sync.syncNow()).status, SyncStatus.done);
    return (device, backup);
  }

  /// Changes something, starts the app again and checks that it is uploaded.
  Future<void> expectChangeKeptAfterStart() async {
    await db.customStatement(
      "UPDATE transactions SET value = -7 WHERE id = 'coffee'",
    );

    await BackupDatabaseService.recoverInterruptedRestore();

    final pending = await db
        .customSelect(
          'SELECT docId FROM syncPending WHERE collection = ?',
          variables: [const Variable('transactions')],
        )
        .get();
    expect([for (final row in pending) row.read<String>('docId')], ['coffee']);
  }

  test('what changes after restoring an old backup is uploaded, although the '
      'restore could not put its copy in place', () async {
    final (device, backup) = await olderBackup();
    final release = await blockRename();

    selectFile(backup);
    expect(
      await BackupDatabaseService(sync: device.sync).importDatabase(),
      isTrue,
    );
    await release();

    await expectChangeKeptAfterStart();
  });

  test('what changes after restoring an old backup is uploaded, although the '
      'phone filled up once it got in', () async {
    final (device, backup) = await olderBackup();
    final restore = _FullAfterSwap(sync: device.sync);

    selectFile(backup);
    expect(await restore.importDatabase(), isTrue);
    restore.freeSpace();

    await expectChangeKeptAfterStart();
  });
}
