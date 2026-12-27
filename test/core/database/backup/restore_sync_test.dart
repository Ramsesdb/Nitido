import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';
import '../../../support/memory_cloud.dart';

/// Stops a synchronization inside of the transaction that saves what it
/// downloaded, just before it counts itself.
class _HoldDownload extends QueryInterceptor {
  final reached = Completer<void>();
  final release = Completer<void>();

  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    if (!reached.isCompleted && args.firstOrNull == 'syncSerial') {
      reached.complete();
      await release.future;
    }
    return executor.runCustom(statement, args);
  }
}

/// A backup of this phone is restored while the changes of another one arrive:
/// none of them can end in the restored data, and the user has to choose.
void main() {
  useAppDatabase();

  late MemoryCloud cloud;
  late Device device;
  late Device other;
  late BackupDatabaseService service;
  late File receipt;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    await db.delete(db.attachments).go();
    cloud = MemoryCloud();
    device = await Device.main(cloud);
    other = await Device.create(cloud);
    service = BackupDatabaseService(sync: device.sync);

    await setPreferences(currency: 'USD');
    await device.addAccount('savings', iniValue: 100);
    await device.addTransaction('bought', -5, 'savings');
    final folder = (await getApplicationDocumentsDirectory()).path;
    receipt = File('$folder/attachments/transaction/receipt.jpg')
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);
    await db
        .into(db.attachments)
        .insert(
          AttachmentInDB(
            id: 'receipt',
            ownerType: 'transaction',
            ownerId: 'bought',
            localPath: 'attachments/transaction/receipt.jpg',
            mimeType: 'image/jpeg',
            sizeBytes: 3,
            role: 'receipt',
            createdAt: DateTime(2026),
          ),
        );
    expect((await device.sync.syncNow()).status, SyncStatus.done);
    expect((await other.sync.syncNow()).status, SyncStatus.done);

    selectFile((await service.exportDatabaseFile(folder)).path);

    // Then the other phone deletes the account and changes the currency
    await other.db.customStatement(
      "INSERT OR REPLACE INTO userSettings VALUES ('preferredCurrency', 'VES')",
    );
    await other.delete(other.db.accounts, 'savings');
    expect((await other.sync.syncNow()).status, SyncStatus.done);
  });

  tearDown(() => other.close());

  Future<List<String>> accountIds() async => [
    for (final account in await db.select(db.accounts).get()) account.id,
  ];

  /// The backup, as it was: its account, its receipt and its settings.
  Future<void> expectRestoredAndAsked() async {
    expect(
      [
        await accountIds(),
        [for (final a in await db.select(db.attachments).get()) a.id],
        receipt.existsSync(),
        appStateSettings[SettingKey.preferredCurrency],
      ],
      [
        ['savings'],
        ['receipt'],
        true,
        'USD',
      ],
    );

    final next = await device.sync.syncNow();

    expect(next.status, SyncStatus.restoredBackup);
    expect(await accountIds(), ['savings']);
  }

  test('a restore asked while the sync saves what it downloaded', () async {
    final hold = _HoldDownload();
    final syncing = device.db.runWithInterceptor(
      device.sync.syncNow,
      interceptor: hold,
    );
    await hold.reached.future;

    final restoring = service.importDatabase();
    // Until the restore is waiting for the sync
    await Future<void>.delayed(const Duration(seconds: 1));
    hold.release.complete();
    await restoring;
    await syncing;

    await expectRestoredAndAsked();
  });

  test('a restore asked while the sync waits for the network', () async {
    Future<bool?>? restoring;
    cloud.onRead = (collection) async {
      if (collection == 'goals' && restoring == null) {
        restoring = service.importDatabase();
        // Slow: the restore would end first if it did not wait for the sync
        await Future<void>.delayed(const Duration(seconds: 1));
      }
    };

    await device.sync.syncNow();
    await restoring;
    cloud.onRead = null;

    await expectRestoredAndAsked();
  });
}
