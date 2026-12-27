import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';
import '../../../support/memory_cloud.dart';

/// What restoring and undoing do with the synchronization and the cloud.
void main() {
  useAppDatabase();

  late MemoryCloud cloud;
  late Device device;
  late BackupDatabaseService service;
  late String backup;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    cloud = MemoryCloud();
    device = await Device.main(cloud);
    service = BackupDatabaseService(sync: device.sync);
    await UserSettingService.instance.setItem(
      SettingKey.firebaseSyncEnabled,
      '1',
    );
    await device.addAccount('account');
    await device.addTransaction('coffee', -2, 'account');
    expect((await device.sync.syncNow()).status, SyncStatus.done);

    final folder = (await getApplicationDocumentsDirectory()).path;
    backup = (await service.exportDatabaseFile(folder)).path;
  });

  Future<void> restore() async {
    selectFile(backup);
    expect(await service.importDatabase(), isTrue);
  }

  /// Undoes and writes something, which must stay in the phone.
  Future<void> undoKeepsItOff() async {
    await service.undoLastRestore();
    await device.addTransaction('private', -5, 'account');

    expect(appStateSettings[SettingKey.firebaseSyncEnabled], '0');
    expect((await device.sync.syncNow()).status, SyncStatus.disabled);
    expect(cloud.ids('transactions'), isNot(contains('private')));
  }

  test(
    'undoing keeps off a synchronization that the user turned off',
    () async {
      await restore();
      await device.sync.setSyncEnabled(false);

      await undoKeepsItOff();
    },
  );

  test('undoing does not turn it on after deleting the cloud', () async {
    await restore();
    // It turns the synchronization off too
    expect((await device.sync.deleteCloudData()).status, SyncStatus.done);

    await undoKeepsItOff();
    expect(cloud.ids('transactions'), isEmpty);
  });

  test('turning it on after deleting the cloud and restoring uploads what the '
      'phone has', () async {
    expect((await device.sync.deleteCloudData()).status, SyncStatus.done);
    await restore();

    await device.sync.setSyncEnabled(true);
    expect((await device.sync.syncNow()).status, SyncStatus.done);

    expect(cloud.ids('accounts'), contains('account'));
    expect(cloud.ids('transactions'), contains('coffee'));
  });
}
