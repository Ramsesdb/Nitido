import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/shared/key_value_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import 'support/file_picker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  final db = AppDB.instance;
  final settings = UserSettingService.instance;

  setUpAll(() async {
    tempRoot = await Directory.systemTemp.createTemp('nitido_restore_test_');
    // The restore asks the synchronization whether the backup is an older one
    SharedPreferences.setMockInitialValues({});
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
    appStateSettings[SettingKey.preferredRateSource] = 'stale';

    var refreshes = 0;
    onGlobalAppStateRefresh = () => refreshes++;
    selectFile(backup.path);

    expect(await BackupDatabaseService().importDatabase(), isTrue);

    expect(appStateSettings[SettingKey.accentColor], 'from-backup');
    expect(appStateSettings[SettingKey.preferredRateSource], isNot('stale'));
    expect(refreshes, 1);

    // The app must also read and write the restored database from now on
    await settings.setItem(SettingKey.accentColor, 'after');
    await settings.initializeGlobalStateMap();
    expect(appStateSettings[SettingKey.accentColor], 'after');

    final integrity = await db.customSelect('PRAGMA integrity_check').get();
    expect(integrity.single.data.values.single, 'ok');
  });

  // In a new phone they would stay on without the permission to show them
  test('restoring keeps the reminders of this device', () async {
    const keys = [
      SettingKey.pendingReminders,
      SettingKey.reviewReminder,
      SettingKey.remindersTime,
    ];
    Future<void> setReminders(List<String?> values) async {
      for (final (index, value) in values.indexed) {
        await settings.setItem(keys[index], value);
      }
    }

    Future<List<String?>> saved() async {
      await settings.initializeGlobalStateMap();
      return [for (final key in keys) appStateSettings[key]];
    }

    await settings.initializeGlobalStateMap();
    await setReminders(['1', '1', '20:00']);
    final backup = await BackupDatabaseService().exportDatabaseFile(
      tempRoot.path,
    );
    await setReminders([null, '0', '08:00']);

    selectFile(backup.path);
    expect(await BackupDatabaseService().importDatabase(), isTrue);

    expect(
      [for (final key in keys) appStateSettings[key]],
      [null, '0', '08:00'],
    );
    expect(await saved(), [null, '0', '08:00']);
  });

  test('the exported file has the last changes', () async {
    await checkpoint();
    await settings.initializeGlobalStateMap();
    await settings.setItem(SettingKey.accentColor, 'still in the WAL');

    final file = await BackupDatabaseService().exportDatabaseFile(
      tempRoot.path,
    );
    final zip = ZipDecoder().decodeBytes(await file.readAsBytes());
    final database = File('${tempRoot.path}/exported.db')
      ..writeAsBytesSync(zip.findFile('database.db')!.content);
    final exported = sqlite3.open(database.path, mode: OpenMode.readOnly);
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
      selectFile(path);
      await expectLater(
        BackupDatabaseService().importDatabase(),
        throwsException,
      );

      expect(appStateSettings[SettingKey.accentColor], 'current');
      await settings.initializeGlobalStateMap();
      expect(appStateSettings[SettingKey.accentColor], 'current');
    }
  });

  group('attachments', () {
    final service = AttachmentsService.instance;

    Directory attachments() => Directory('${tempRoot.path}/attachments');

    Future<File> attach(String owner) async {
      final source = File('${tempRoot.path}/$owner.txt')
        ..writeAsStringSync('receipt of $owner');

      return service.resolveFile(
        await service.attach(
          ownerType: AttachmentOwnerType.transaction,
          ownerId: owner,
          sourceFile: source,
        ),
      );
    }

    /// Writes a zip with the current database and other [files].
    Future<File> createZip(Map<String, String> files) async {
      final database = File('${tempRoot.path}/to_zip.db');
      if (database.existsSync()) database.deleteSync();
      await db.customStatement('VACUUM INTO ?', [database.path]);

      final archive = Archive()
        ..addFile(
          ArchiveFile(
            'database.db',
            database.lengthSync(),
            database.readAsBytesSync(),
          ),
        );
      files.forEach(
        (name, content) => archive.addFile(ArchiveFile.string(name, content)),
      );

      return File('${tempRoot.path}/crafted.zip')
        ..writeAsBytesSync(ZipEncoder().encode(archive)!);
    }

    setUp(() async {
      await db.delete(db.attachments).go();
      if (attachments().existsSync()) {
        attachments().deleteSync(recursive: true);
      }
    });

    test('they come back in another device', () async {
      final receipt = await attach('one');
      final deleted = await attach('two');
      await db.customStatement("DELETE FROM attachments WHERE ownerId = 'two'");

      final folder = Directory('${tempRoot.path}/new folder');
      final backup = await BackupDatabaseService().exportDatabaseFile(
        folder.path,
      );
      expect(backup.path, endsWith('.zip'));

      await db.delete(db.attachments).go();
      attachments().deleteSync(recursive: true);

      selectFile(backup.path);
      expect(await BackupDatabaseService().importDatabase(), isTrue);

      expect(receipt.readAsStringSync(), 'receipt of one');
      expect(deleted.existsSync(), isFalse);
      expect(await db.select(db.attachments).get(), hasLength(1));
    });

    test('the current files are not deleted', () async {
      final backup = await BackupDatabaseService().exportDatabaseFile(
        tempRoot.path,
      );
      final receipt = await attach('newer');

      selectFile(backup.path);
      await BackupDatabaseService().importDatabase();
      expect(receipt.existsSync(), isTrue);

      // So the receipt is still there when going back
      await BackupDatabaseService().undoLastRestore();
      expect(await db.select(db.attachments).get(), hasLength(1));
    });

    test('a zip can not write outside of their folder', () async {
      final names = [
        '../outside.txt',
        'attachments/../../outside.txt',
        'attachments/../outside.txt',
        '/outside.txt',
        r'attachments\..\outside.txt',
        'outside.txt',
        // Not in the table
        'attachments/transaction/unknown.txt',
      ];

      for (final (index, name) in names.take(6).indexed) {
        await db.customStatement(
          'INSERT INTO attachments '
          '(id, ownerType, ownerId, localPath, mimeType, sizeBytes) '
          "VALUES (?, 'transaction', 'x', ?, 'text/plain', 1)",
          ['$index', name],
        );
      }

      selectFile((await createZip({for (final name in names) name: 'x'})).path);
      expect(await BackupDatabaseService().importDatabase(), isTrue);

      final written = [
        ...tempRoot.parent.listSync(),
        ...tempRoot.listSync(recursive: true),
      ].map((file) => file.path);
      expect(
        written.where((path) => path.contains(RegExp('outside|unknown'))),
        isEmpty,
      );
    });

    test('a damaged zip changes nothing', () async {
      await attach('one');
      final backup = await BackupDatabaseService().exportDatabaseFile(
        tempRoot.path,
      );
      final bytes = await backup.readAsBytes();
      await settings.setItem(SettingKey.accentColor, 'kept');

      final noDatabase = Archive()..addFile(ArchiveFile.string('a.txt', 'a'));
      final receipt = latin1.encode('receipt of one');
      final start = [
        for (var i = 0; i < bytes.length - receipt.length; i++)
          if (listEquals(bytes.sublist(i, i + receipt.length), receipt)) i,
      ].single;

      for (final damaged in [
        bytes.sublist(0, bytes.length ~/ 2),
        [...bytes]..[start] ^= 1,
        ZipEncoder().encode(noDatabase)!,
      ]) {
        await backup.writeAsBytes(damaged);
        selectFile(backup.path);
        await expectLater(
          BackupDatabaseService().importDatabase(),
          throwsA(isA<InvalidBackupException>()),
        );
        await settings.initializeGlobalStateMap();
        expect(appStateSettings[SettingKey.accentColor], 'kept');
      }
    });
  });

  test('a backup of a newer version is rejected', () async {
    await settings.initializeGlobalStateMap();
    await settings.setItem(SettingKey.accentColor, 'current');

    final file = File('${tempRoot.path}/newer.db');
    await db.customStatement('VACUUM INTO ?', [file.path]);
    sqlite3.open(file.path)
      ..execute(
        "UPDATE appData SET appDataValue = '${db.schemaVersion + 1}' "
        "WHERE appDataKey = 'dbVersion'",
      )
      ..execute("UPDATE userSettings SET settingValue = 'newer'")
      ..dispose();

    selectFile(file.path);
    await expectLater(
      BackupDatabaseService().importDatabase(),
      throwsA(
        isA<InvalidBackupException>().having(
          (error) => error.message,
          'message',
          t.backup.import.newer_version,
        ),
      ),
    );

    await settings.initializeGlobalStateMap();
    expect(appStateSettings[SettingKey.accentColor], 'current');
  });

  test('nothing changes if the current data can not be copied', () async {
    await settings.initializeGlobalStateMap();
    await settings.setItem(SettingKey.accentColor, 'backup');
    final backup = await BackupDatabaseService().exportDatabaseFile(
      tempRoot.path,
    );
    await settings.setItem(SettingKey.accentColor, 'current');

    // Nothing can be written there
    final obstacle = Directory('${await db.preRestoreBackupPath}.tmp')
      ..createSync();
    addTearDown(obstacle.deleteSync);

    selectFile(backup.path);
    await expectLater(
      BackupDatabaseService().importDatabase(),
      throwsA(
        isA<InvalidBackupException>().having(
          (error) => error.message,
          'message',
          t.backup.import.copy_failed,
        ),
      ),
    );

    await settings.initializeGlobalStateMap();
    expect(appStateSettings[SettingKey.accentColor], 'current');
  });

  test('a good backup replaces a damaged database', () async {
    await settings.initializeGlobalStateMap();
    await settings.setItem(SettingKey.accentColor, 'backup');
    final backup = await BackupDatabaseService().exportDatabaseFile(
      tempRoot.path,
    );
    await settings.setItem(SettingKey.accentColor, 'damaged');

    // Break a page that the app does not need to start
    final page = await db
        .customSelect("SELECT rootpage FROM sqlite_master WHERE name = 'tags'")
        .map((row) => row.read<int>('rootpage'))
        .getSingle();
    final size = await db
        .customSelect('PRAGMA page_size')
        .map((row) => row.read<int>('page_size'))
        .getSingle();
    await checkpoint();
    File(await db.databasePath).openSync(mode: FileMode.append)
      ..setPositionSync((page - 1) * size)
      ..writeFromSync(List.filled(size, 0xAB))
      ..closeSync();
    // The app reads the pages again when others have changed the file
    sqlite3.open(await db.databasePath)
      ..execute('CREATE TABLE other (id INTEGER)')
      ..execute('DROP TABLE other')
      ..dispose();
    await expectLater(
      db.customStatement('VACUUM INTO ?', ['${tempRoot.path}/damaged.db']),
      throwsA(anything),
    );

    selectFile(backup.path);
    expect(await BackupDatabaseService().importDatabase(), isTrue);

    expect(appStateSettings[SettingKey.accentColor], 'backup');
    final integrity = await db.customSelect('PRAGMA integrity_check').get();
    expect(integrity.single.data.values.single, 'ok');
  });

  test('a restore can be undone, also after a failed one', () async {
    final service = BackupDatabaseService();
    await settings.initializeGlobalStateMap();
    await settings.setItem(SettingKey.accentColor, 'backup');
    final backup = await service.exportDatabaseFile(tempRoot.path);
    await settings.setItem(SettingKey.accentColor, 'before');

    selectFile(backup.path);
    await service.importDatabase();
    expect(appStateSettings[SettingKey.accentColor], 'backup');

    // It passes the checks, but it can not be migrated
    final broken = File('${tempRoot.path}/broken.db');
    sqlite3.open(broken.path)
      ..execute('CREATE TABLE appData (appDataKey TEXT, appDataValue TEXT)')
      ..execute("INSERT INTO appData VALUES ('dbVersion', '20')")
      ..dispose();
    selectFile(broken.path);
    await expectLater(service.importDatabase(), throwsException);
    expect(appStateSettings[SettingKey.accentColor], 'backup');

    expect(await service.getPreviousDatabase(), isNotNull);
    await service.undoLastRestore();
    expect(appStateSettings[SettingKey.accentColor], 'before');

    await service.undoLastRestore();
    expect(appStateSettings[SettingKey.accentColor], 'backup');
  });
}
