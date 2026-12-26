import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/shared/key_value_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:sqlite3/sqlite3.dart';

class _FakeFilePicker extends FilePicker {
  _FakeFilePicker(this.path);

  final String path;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    bool? allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      FilePickerResult([PlatformFile(name: 'backup', size: 0, path: path)]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  final db = AppDB.instance;
  final settings = UserSettingService.instance;

  setUpAll(() async {
    tempRoot = await Directory.systemTemp.createTemp('nitido_restore_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tempRoot.path,
        );
  });

  tearDown(() => onGlobalAppStateRefresh = null);

  tearDownAll(() async {
    await db.close();
    await tempRoot.delete(recursive: true);
  });

  Future<void> checkpoint() =>
      db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();

  test('restoring a backup reloads the cached settings', () async {
    await settings.initializeGlobalStateMap();
    await settings.setItem(SettingKey.accentColor, 'from-backup');
    await checkpoint();

    final backup = await File(
      await db.databasePath,
    ).copy('${tempRoot.path}/backup.db');

    await settings.setItem(SettingKey.accentColor, 'newer');

    // A cached key that the restored database does not have
    appStateSettings[SettingKey.activeAiProvider] = 'stale';

    var refreshes = 0;
    onGlobalAppStateRefresh = () => refreshes++;
    FilePicker.platform = _FakeFilePicker(backup.path);

    expect(await BackupDatabaseService().importDatabase(), isTrue);

    expect(appStateSettings[SettingKey.accentColor], 'from-backup');
    expect(appStateSettings[SettingKey.activeAiProvider], isNot('stale'));
    expect(refreshes, 1);

    // The app must also read and write the restored database from now on
    await settings.setItem(SettingKey.accentColor, 'after');
    await settings.initializeGlobalStateMap();
    expect(appStateSettings[SettingKey.accentColor], 'after');

    final integrity = await db.customSelect('PRAGMA integrity_check').get();
    expect(integrity.single.data.values.single, 'ok');
  });

  test('the exported file has the last changes', () async {
    await checkpoint();
    await settings.initializeGlobalStateMap();
    await settings.setItem(SettingKey.accentColor, 'still in the WAL');

    final file = await BackupDatabaseService().exportDatabaseFile(
      tempRoot.path,
    );
    final exported = sqlite3.open(file.path, mode: OpenMode.readOnly);
    addTearDown(exported.dispose);

    expect(
      exported.select(
        "SELECT settingValue FROM userSettings WHERE settingKey = 'accentColor'",
      ),
      [
        {'settingValue': 'still in the WAL'},
      ],
    );
  });

  test('the settings of other versions of the app are ignored', () async {
    await db.customStatement(
      "INSERT INTO userSettings VALUES ('fromTheFuture', '1'), "
      "('transactionMobileMode', '1')",
    );

    await settings.initializeGlobalStateMap();
    expect(appStateSettings[SettingKey.preferredCurrency], isNotNull);
  });

  test('an invalid backup leaves the data and settings untouched', () async {
    await settings.initializeGlobalStateMap();
    await settings.setItem(SettingKey.accentColor, 'current');

    // Valid SQLite file, but not a database of the app
    sqlite3.open('${tempRoot.path}/other.db')
      ..execute('CREATE TABLE foo (id INTEGER)')
      ..dispose();
    final notADb = File('${tempRoot.path}/not_a_db.txt')
      ..writeAsStringSync('hello' * 1000);

    for (final path in ['${tempRoot.path}/other.db', notADb.path]) {
      FilePicker.platform = _FakeFilePicker(path);
      await expectLater(
        BackupDatabaseService().importDatabase(),
        throwsException,
      );

      expect(appStateSettings[SettingKey.accentColor], 'current');
      await settings.initializeGlobalStateMap();
      expect(appStateSettings[SettingKey.accentColor], 'current');
    }
  });
}
