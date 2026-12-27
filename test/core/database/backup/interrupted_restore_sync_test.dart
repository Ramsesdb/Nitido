import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';
import '../../../support/memory_cloud.dart';

/// The app is closed just after the data was replaced.
class _ClosedWhileRestoring extends BackupDatabaseService {
  _ClosedWhileRestoring({super.sync});

  final reached = Completer<void>();

  @override
  Future<void> replaceDatabase(String dbPath, String newPath) async {
    await super.replaceDatabase(dbPath, newPath);
    if (dbPath != await db.databasePath) return;

    reached.complete();
    await Completer<void>().future;
  }
}

void main() {
  useAppDatabase();

  // The restore never ends, so this is the only test of the file
  test('a backup whose restore was cut does not upload over the cloud what it '
      'had not uploaded', () async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    final cloud = MemoryCloud();
    final device = await Device.main(cloud);
    await device.addAccount('account');
    await device.addTransaction('coffee', -2, 'account');
    expect((await device.sync.syncNow()).status, SyncStatus.done);

    Future<void> setValue(double value) => db.customStatement(
      "UPDATE transactions SET value = ? WHERE id = 'coffee'",
      [value],
    );

    // A backup made without connection, then the user corrects it
    await setValue(-20);
    final folder = (await getApplicationDocumentsDirectory()).path;
    final backup = await BackupDatabaseService(
      sync: device.sync,
    ).exportDatabaseFile(folder);
    await setValue(-4);
    expect((await device.sync.syncNow()).status, SyncStatus.done);

    final service = _ClosedWhileRestoring(sync: device.sync);
    selectFile(backup.path);
    unawaited(service.importDatabase());
    await service.reached.future;

    // The next start: another connection to the same data
    final next = '$folder/next.db';
    for (final suffix in ['', '-wal']) {
      final file = File('${await db.databasePath}$suffix');
      if (await file.exists()) await file.copy('$next$suffix');
    }
    final restarted = AppDB.forTesting(NativeDatabase(File(next)));
    final sync = FirebaseSyncService.forTesting(
      restarted,
      device: 'device0',
      uid: () => 'me',
      signOut: () async {},
      openCloud: (_) => cloud,
    );

    expect((await sync.syncNow()).status, SyncStatus.restoredBackup);
    expect((await sync.downloadEverything()).status, SyncStatus.done);
    expect(cloud['transactions/coffee']!['value'], -4);
    await restarted.close();
  });
}
