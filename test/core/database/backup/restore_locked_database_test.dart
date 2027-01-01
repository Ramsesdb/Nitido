import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:sqlite3/sqlite3.dart';

/// Another connection has the database locked when the app starts, after a
/// restore of old data was cut.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the app does not go on without knowing if the data is old',
    () async {
      final folder = await Directory.systemTemp.createTemp('nitido_locked_');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => folder.path,
          );
      final db = AppDB.instance;
      final data = await File(
        'assets/sql/samples/v8_sample.db',
      ).copy(await db.databasePath);
      final other = sqlite3.open(data.path)
        ..execute("INSERT INTO appData VALUES ('unfinishedRestore', '1')")
        ..execute('BEGIN EXCLUSIVE');

      // Going on would migrate it, and upload all of it over the cloud
      await expectLater(
        BackupDatabaseService.recoverInterruptedRestore(),
        throwsA(isA<SqliteException>()),
      );

      other
        ..execute('ROLLBACK')
        ..dispose();
      await BackupDatabaseService.recoverInterruptedRestore();

      final pending = await db
          .customSelect('SELECT COUNT(*) AS n FROM syncPending')
          .getSingle();
      expect(pending.read<int>('n'), 0);

      await db.close();
      await folder.delete(recursive: true);
    },
    timeout: const Timeout(Duration(minutes: 1)),
  );
}
