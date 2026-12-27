import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';
import '../../../support/memory_cloud.dart';

/// What a download keeps after restoring a backup.
void main() {
  useAppDatabase();

  late MemoryCloud cloud;
  late Device device;
  late BackupDatabaseService service;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    cloud = MemoryCloud();
    device = await Device.main(cloud);
    service = BackupDatabaseService(sync: device.sync);

    await device.addAccount('account');
    await device.addTransaction('bought', -1, 'account');
    await device.addTransaction('coffee', -2, 'account');
    await device.addTransaction('bus', -3, 'account');
    expect((await device.sync.syncNow()).status, SyncStatus.done);
  });

  Future<void> setValue(String id, double value) => db.customStatement(
    'UPDATE transactions SET value = ? WHERE id = ?',
    [value, id],
  );

  Future<String> export() async {
    final folder = (await getApplicationDocumentsDirectory()).path;
    return (await service.exportDatabaseFile(folder)).path;
  }

  test('only what changed after restoring is kept', () async {
    // Not uploaded when the backup is made: older than the cloud
    await setValue('coffee', -20);
    selectFile(await export());
    await setValue('coffee', -4);
    expect((await device.sync.syncNow()).status, SyncStatus.done);

    expect(await service.importDatabase(), isTrue);
    await setValue('bought', -9);
    await db.customStatement("DELETE FROM transactions WHERE id = 'bus'");

    expect((await device.sync.downloadEverything()).status, SyncStatus.done);
    expect(await device.transactions(), {'bought': -9, 'coffee': -4});
    expect(cloud['transactions/bought']!['value'], -9);
    expect(cloud.ids('transactions'), {'bought', 'coffee'});
  });

  test('a backup of the last synchronization keeps what it had not '
      'uploaded', () async {
    // Without connection when the backup is made
    await setValue('coffee', -5);
    selectFile(await export());

    expect(await service.importDatabase(), isTrue);

    expect((await device.sync.syncNow()).status, SyncStatus.done);
    expect(cloud['transactions/coffee']!['value'], -5);
  });

  test('undoing a restore keeps what was waiting to be uploaded', () async {
    selectFile(await export());
    await setValue('coffee', -6);

    expect(await service.importDatabase(), isTrue);
    await service.undoLastRestore();

    expect((await device.sync.syncNow()).status, SyncStatus.done);
    expect(cloud['transactions/coffee']!['value'], -6);
  });
}
