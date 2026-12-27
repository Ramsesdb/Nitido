import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/auto_import/binance/binance_sync_state.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/app_database.dart';
import '../support/file_picker.dart';
import '../support/memory_cloud.dart';
import 'support/fake_binance.dart';
import 'support/fake_listener.dart';

/// Between restoring a backup and choosing the data of the cloud, nothing that
/// runs by itself may write over it: what is written wins over the cloud.
void main() {
  useAppDatabase();

  late MemoryCloud cloud;
  late Device device;
  late BackupDatabaseService service;
  late FakeBinance binance;

  setUp(() async {
    FakeListener();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    await (db.delete(
      db.appData,
    )..where((t) => t.appDataKey.equalsValue(AppDataKey.binanceSync))).go();
    cloud = MemoryCloud();
    device = await Device.main(cloud);
    service = BackupDatabaseService(sync: device.sync);
    binance = FakeBinance()..spotUsdt = 60;
    await device.addAccount('Binance', iniValue: 500);
    for (final key in [
      SettingKey.autoImportEnabled,
      SettingKey.binanceApiEnabled,
    ]) {
      await UserSettingService.instance.setItem(
        key,
        '1',
        updateGlobalState: true,
      );
    }
    // The balance of this account is the one of Binance
    await BinanceSyncState(db).setBalanceDate('Binance', DateTime.now());
    expect((await device.sync.syncNow()).status, SyncStatus.done);
  });

  Future<String> export() async {
    final folder = (await getApplicationDocumentsDirectory()).path;
    return (await service.exportDatabaseFile(folder)).path;
  }

  /// The data as the version of before the schema 30 had it.
  Future<String> exportAsOld() async {
    final folder = (await getApplicationDocumentsDirectory()).path;
    final path = '$folder/old-${DateTime.now().microsecondsSinceEpoch}.db';
    await db.customStatement('VACUUM INTO ?', [path]);
    sqlite3.open(path)
      ..execute("INSERT OR REPLACE INTO appData VALUES ('dbVersion', '29')")
      ..execute("DELETE FROM appData WHERE appDataKey = 'binanceSync'")
      ..dispose();
    expect(await File(path).exists(), isTrue);
    return path;
  }

  Future<AccountInDB?> account() => (db.select(
    db.accounts,
  )..where((a) => a.id.equals('Binance'))).getSingleOrNull();

  Future<void> close() async {
    await (db.update(db.accounts)..where((a) => a.id.equals('Binance'))).write(
      AccountsCompanion(closingDate: Value(DateTime.now())),
    );
    expect((await device.sync.syncNow()).status, SyncStatus.done);
  }

  Future<void> restore(String path) async {
    selectFile(path);
    expect(await service.importDatabase(), isTrue);
    expect(await device.sync.isWaitingForChoice(), isTrue);
  }

  Future<void> readBinance() async =>
      (await binance.createSource(null, device.sync)).poll();

  Future<void> useCloud() async =>
      expect((await device.sync.downloadEverything()).status, SyncStatus.done);

  for (final isOld in [false, true]) {
    final name = isOld ? 'a backup of the old version' : 'a backup';

    test('reading Binance before using the cloud does not undo what '
        'happened after $name', () async {
      final path = isOld ? await exportAsOld() : await export();
      await close();
      await restore(path);

      await readBinance();
      await useCloud();

      expect((await account())!.closingDate, isNotNull);
    });
  }

  test('a read that started before the restore does not write in it', () async {
    final path = await export();
    await close();

    // As the one that starts when the app comes back from the file picker,
    // still asking Binance when the backup gets in
    binance.gate = Completer<void>();
    final poll = (await binance.createSource(null, device.sync)).poll();
    await Future<void>.delayed(const Duration(milliseconds: 100));

    await restore(path);
    binance.gate!.complete();
    await poll;
    await useCloud();

    expect((await account())!.closingDate, isNotNull);
  });

  test('an account deleted after the backup does not come back', () async {
    final path = await export();
    await (db.delete(db.accounts)..where((a) => a.id.equals('Binance'))).go();
    expect((await device.sync.syncNow()).status, SyncStatus.done);

    await restore(path);
    await readBinance();
    await useCloud();

    expect(await account(), isNull);
    expect(cloud.ids('accounts'), isNot(contains('Binance')));
  });

  test('after choosing, the balance is followed again', () async {
    final path = await export();
    await device.addAccount('Cash');
    expect((await device.sync.syncNow()).status, SyncStatus.done);
    await restore(path);
    await useCloud();

    await readBinance();

    expect((await account())!.iniValue, closeTo(60, 0.001));
  });
}
