import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';

/// The data is replaced while the app is running, so anything can be writing.
void main() {
  useAppDatabase();

  const folders = MethodChannel('plugins.flutter.io/path_provider');
  const assets = 'flutter/assets';
  const lastMigration = 'assets/sql/migrations/v33.sql';

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final service = BackupDatabaseService();

  late String folder;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    folder = (await getApplicationDocumentsDirectory()).path;
  });

  Future<List<String>> accountIds() async => [
    for (final account in await db.select(db.accounts).get()) account.id,
  ];

  /// Different statements and a transaction, as the screens of the app do.
  Future<void> expectCanSave() async {
    await addAccount('after');
    await addTransaction('after', -1, account: 'after');
    await UserSettingService.instance.setItem(SettingKey.accentColor, 'after');
    await db.transaction(() async {
      await db.select(db.accounts).get();
      await db.delete(db.transactionTags).go();
    });
  }

  /// Runs [replace], and meanwhile [write]: it starts the first time that
  /// [replace] asks for a folder, and returns once it has read.
  Future<void> whileWriting(
    Future<void> Function() replace,
    Future<void> Function(void Function() read, Future<void> replaced) write,
  ) async {
    final replaced = Completer<void>();
    final read = Completer<void>();
    final outside = Zone.current;
    Future<void>? writing;

    messenger.setMockMethodCallHandler(folders, (_) async {
      writing ??= outside.run(() => write(read.complete, replaced.future));
      await read.future;
      return folder;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(folders, (_) async => folder),
    );

    try {
      await replace();
    } finally {
      replaced.complete();
    }

    expect(writing, isNotNull);
    await writing;
  }

  /// A transaction that reads before the data is replaced, and writes after it
  /// if it can.
  Future<void> openTransaction(void Function() read, Future<void> replaced) =>
      db.transaction(() async {
        await db.select(db.accounts).get();
        read();
        await Future.any([
          replaced,
          Future<void>.delayed(const Duration(seconds: 2)),
        ]);
        await addAccount('open');
      });

  group('a transaction open while the data is replaced does not stop the app '
      'from saving:', () {
    late String backup;

    setUp(() async {
      await addAccount('in the backup');
      backup = (await service.exportDatabaseFile(folder)).path;
      await addAccount('newer');
    });

    test('restoring a zip', () async {
      selectFile(backup);
      await whileWriting(service.importDatabase, openTransaction);

      expect(await accountIds(), ['in the backup']);
      await expectCanSave();
    });

    test('restoring a database', () async {
      final file = '$folder/copy.db';
      await db.customStatement('VACUUM INTO ?', [file]);
      selectFile(file);
      await whileWriting(service.importDatabase, openTransaction);

      expect(await accountIds(), ['in the backup', 'newer']);
      await expectCanSave();
    });

    test('undoing a restore', () async {
      selectFile(backup);
      await service.importDatabase();

      await whileWriting(service.undoLastRestore, openTransaction);

      expect(await accountIds(), ['in the backup', 'newer']);
      await expectCanSave();
    });

    test('a restore that fails', () async {
      // It passes the checks, but it can not be migrated
      final broken = '$folder/broken.db';
      sqlite3.open(broken)
        ..execute('CREATE TABLE appData (appDataKey TEXT, appDataValue TEXT)')
        ..execute("INSERT INTO appData VALUES ('dbVersion', '20')")
        ..dispose();
      selectFile(broken);

      await whileWriting(
        () => expectLater(
          service.importDatabase(),
          throwsA(isA<InvalidBackupException>()),
        ),
        openTransaction,
      );

      // It was saved before the data was copied to go back to it
      expect(await accountIds(), ['in the backup', 'newer', 'open']);
      await expectCanSave();
    });
  });

  group('what is written while an old backup is being restored', () {
    /// A backup of the version 32, without the changes of the next one.
    Future<String> oldBackup({bool isBroken = false}) async {
      final file = '$folder/v32.db';
      if (File(file).existsSync()) File(file).deleteSync();
      await db.customStatement('VACUUM INTO ?', [file]);

      final database = sqlite3.open(file);
      final table =
          database
                  .select(
                    "SELECT sql FROM sqlite_master WHERE name = 'pendingImports'",
                  )
                  .single['sql']
              as String;
      final oldTable = table.replaceFirst(
        RegExp(r'CHECK\s*\(\s*channel IN \([^)]*\)\s*\)'),
        "CHECK(channel IN ('sms', 'notification', 'api'))",
      );
      expect(oldTable, isNot(table));

      database
        ..execute('DROP TABLE pendingImports')
        // The migration needs the table: without it, it fails
        ..execute(isBroken ? 'CREATE TABLE other (id TEXT)' : oldTable)
        ..execute(
          "UPDATE appData SET appDataValue = '32' "
          "WHERE appDataKey = 'dbVersion'",
        )
        ..dispose();

      return file;
    }

    /// Calls [write] when the restore is about to migrate the data.
    Future<void> whenMigrating(
      Future<void> Function() restore,
      Future<void> Function() write,
    ) async {
      final outside = Zone.current;
      Future<void>? writing;

      rootBundle.evict(lastMigration);
      messenger.setMockMessageHandler(assets, (message) async {
        final asset = Uri.decodeFull(
          utf8.decode(
            message!.buffer.asUint8List(
              message.offsetInBytes,
              message.lengthInBytes,
            ),
          ),
        );
        if (asset == lastMigration) writing ??= outside.run(write);

        return ByteData.sublistView(await File(asset).readAsBytes());
      });
      addTearDown(() => messenger.setMockMessageHandler(assets, null));

      await restore();

      expect(writing, isNotNull);
      await writing;
    }

    test('waits for the migration', () async {
      final copy = File(await db.preMigrationBackupPath);
      if (copy.existsSync()) copy.deleteSync();
      final backup = await oldBackup();
      selectFile(backup);
      final settings = UserSettingService.instance;
      // Screens that are watching: they must not block the restore, and what
      // they already have must not be taken for the restored data
      final watching = [
        db.select(db.accounts).watch().listen((_) {}),
        settings.getSettingFromDB(SettingKey.userName).listen((_) {}),
        AppDataService.instance
            .getAppDataItem(AppDataKey.dbVersion)
            .listen((_) {}),
      ];
      addTearDown(() => Future.wait([for (final w in watching) w.cancel()]));

      String? seenVersion;
      await whenMigrating(service.importDatabase, () async {
        final setting = settings.setItem(SettingKey.userName, 'written');
        await db.transaction(() async {
          seenVersion = await db
              .customSelect(
                'SELECT appDataValue FROM appData '
                "WHERE appDataKey = 'dbVersion'",
              )
              .map((row) => row.read<String>('appDataValue'))
              .getSingle();
          // The old table does not accept this channel
          await db.customStatement(
            'INSERT INTO pendingImports '
            '(id, amount, currencyId, date, type, rawText, channel) '
            "VALUES ('pasted', 1, 'USD', '2026-01-01', 'E', '', 'ai')",
          );
        });
        await setting;
      });

      expect(seenVersion, '${db.schemaVersion}');
      // The copy made before migrating is still made
      final before = sqlite3.open(await db.preMigrationBackupPath);
      addTearDown(before.dispose);
      expect(
        before
            .select(
              'SELECT appDataValue FROM appData '
              "WHERE appDataKey = 'dbVersion'",
            )
            .single['appDataValue'],
        '32',
      );
      expect(await db.select(db.pendingImports).get(), hasLength(1));
      // Saved after the settings of the backup were loaded
      expect(appStateSettings[SettingKey.userName], 'written');
      await expectCanSave();
    });

    test('is not lost if the restore fails', () async {
      await addAccount('mine');
      final backup = await oldBackup(isBroken: true);
      selectFile(backup);

      await whenMigrating(
        () => expectLater(
          service.importDatabase(),
          throwsA(isA<InvalidBackupException>()),
        ),
        () => addAccount('written'),
      );

      expect(await accountIds(), unorderedEquals(['mine', 'written']));
      await expectCanSave();
    });
  });
}
