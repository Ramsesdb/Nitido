import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:sqlite3/sqlite3.dart';

/// The app is closed while the data of a backup of an old version, older than
/// the cloud, is being migrated: it gets in first, and migrates afterwards.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('what the migrations note down is not uploaded either', () async {
    final folder = await Directory.systemTemp.createTemp('nitido_cut_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => folder.path,
        );
    final db = AppDB.instance;
    // It does not have the syncPending table, that v31 fills with everything
    final data = await File(
      'assets/sql/samples/v8_sample.db',
    ).copy(await db.databasePath);
    sqlite3.open(data.path)
      ..execute("INSERT INTO appData VALUES ('unfinishedRestore', '1')")
      // v33 creates it: the first migration fails, as with the database busy
      ..execute('CREATE TABLE pendingImports_new (id TEXT)')
      ..dispose();
    await File(await db.completeRestoreCopyPath).writeAsString('before');

    // The app does not go on: a later query would migrate and leave all of it
    // as not uploaded
    await expectLater(
      BackupDatabaseService.recoverInterruptedRestore(),
      throwsA(anything),
    );

    sqlite3.open(data.path)
      ..execute('DROP TABLE pendingImports_new')
      ..dispose();
    await BackupDatabaseService.recoverInterruptedRestore();

    Future<Object?> read(String sql) async =>
        (await db.customSelect(sql).getSingle()).data.values.single;
    expect(
      await read(
        "SELECT appDataValue FROM appData WHERE appDataKey = 'dbVersion'",
      ),
      '${db.schemaVersion}',
    );
    expect(await read('SELECT COUNT(*) FROM syncPending'), 0);
    expect(
      await read(
        'SELECT COUNT(*) FROM appData '
        "WHERE appDataKey = 'unfinishedRestore'",
      ),
      0,
    );
    expect(await File(await db.preRestoreBackupPath).readAsString(), 'before');

    await db.close();
    await folder.delete(recursive: true);
  });
}
