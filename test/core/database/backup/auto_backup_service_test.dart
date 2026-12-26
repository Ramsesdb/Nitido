import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/auto_backup_logic.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/backup/backup_folder.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../../support/app_database.dart';
import '../../../support/fake_backup_saf.dart';
import '../../../support/file_picker.dart';
import '../../../support/held_backup_folder.dart';

enum _Fault { none, noSpace, truncated }

/// A folder where a copy can go wrong while it is being written
class _FaultyFolder extends DirectoryBackupFolder {
  _FaultyFolder(super.directory, this.fault);

  final _Fault fault;

  @override
  Future<BackupFile> write(
    File source,
    String name, {
    String mimeType = 'application/octet-stream',
  }) async {
    if (fault == _Fault.none) {
      return super.write(source, name, mimeType: mimeType);
    }

    final bytes = await source.readAsBytes();
    final half = File(path.join(directory, name));
    await half.writeAsBytes(bytes.sublist(0, bytes.length ~/ 2));
    if (fault == _Fault.noSpace) {
      throw const FileSystemException('No space left on device');
    }

    return BackupFile(name: name, uri: half.path, size: bytes.length ~/ 2);
  }
}

void main() {
  useAppDatabase();

  final service = AutoBackupService.instance;
  final settings = UserSettingService.instance;
  final appData = AppDataService.instance;

  late Directory folder;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('nitido_copies_');
    service.resetForTesting();
    for (final key in [
      SettingKey.autoBackupEnabled,
      SettingKey.autoBackupFolder,
      SettingKey.autoBackupFrequency,
      SettingKey.autoBackupKeep,
    ]) {
      await settings.setItem(key, null);
    }
    for (final key in [
      AppDataKey.autoBackupLastDate,
      AppDataKey.autoBackupLastError,
      AppDataKey.autoBackupSavedCopies,
      AppDataKey.autoBackupCompleteCopy,
      AppDataKey.lastBackupTransactionCount,
    ]) {
      await appData.setItem(key, null);
    }
    await appData.setItem(AppDataKey.onboarded, '1');

    await addAccount('account');
    await addTransaction('t1', -5, account: 'account');
  });

  tearDown(() async {
    service.resetForTesting();
    await folder.delete(recursive: true);
  });

  Future<void> turnOn({int keep = 3}) async {
    await settings.setItem(SettingKey.autoBackupFolder, folder.path);
    await settings.setItem(SettingKey.autoBackupKeep, '$keep');
    await settings.setItem(SettingKey.autoBackupEnabled, '1');
  }

  List<String> names() =>
      [for (final entity in folder.listSync()) path.basename(entity.path)]
        ..sort();

  /// Copies that are in the folder, that this installation did not save
  List<String> addOtherCopies(int count) => [
    for (var i = 1; i <= count; i++)
      (File(
        path.join(folder.path, 'nitido_autobackup_2026010${i}_090000.zip'),
      )..writeAsStringSync('old copy $i')).uri.pathSegments.last,
  ];

  /// The copies that this installation saved in previous weeks
  Future<List<String>> addOwnCopies(int count) async {
    final copies = addOtherCopies(count);
    await appData.setItem(AppDataKey.autoBackupSavedCopies, copies.join('\n'));
    return copies;
  }

  String newCopy(List<String> before) =>
      names().singleWhere((name) => !before.contains(name));

  /// Saves a copy and returns its name
  Future<String> copy() async {
    final before = names();
    await service.backupNow();
    return newCopy(before);
  }

  /// A zip of the current data, out of the folder of the copies
  Future<File> export() async {
    final exported = await Directory.systemTemp.createTemp('nitido_export_');
    addTearDown(() => exported.delete(recursive: true));
    return BackupDatabaseService().exportDatabaseFile(exported.path);
  }

  group('a copy', () {
    test('is a zip that can be restored, and is recorded', () async {
      await turnOn();

      await service.backupNow();

      final name = names().single;
      expect(name, matches(AutoBackupLogic.fileNamePattern));
      final zip = File(path.join(folder.path, name));
      expect(await BackupDatabaseService().verifyBackup(zip), (
        transactions: 1,
        missingFiles: 0,
      ));
      expect(
        service.lastBackupDate!.difference(DateTime.now()).inMinutes.abs(),
        0,
      );
      expect(service.lastError, isNull);
      expect(appStateData[AppDataKey.lastBackupTransactionCount], '1');
    });

    test('keeps only the last ones that it saved, and deletes no other '
        'file', () async {
      await turnOn(keep: 3);
      // Of another phone, or from before the data was deleted
      final others = [
        ...addOtherCopies(4),
        'nitido-20200101-100000.zip',
        'photo.jpg',
      ];
      for (final other in others.skip(4)) {
        File(path.join(folder.path, other)).writeAsStringSync('mine');
      }
      // Left by a copy that was interrupted
      final partial = 'nitido_autobackup_20260105_090000.zip.part';
      File(path.join(folder.path, partial)).writeAsStringSync('half');

      final mine = [for (var i = 0; i < 5; i++) await copy()];

      expect(names(), [...others, ...mine.skip(2)]..sort());
    });

    test('pushes out first the ones saved first, not the ones with the oldest '
        'date', () async {
      await turnOn(keep: 3);
      // Saved while the clock of the phone was ahead
      final ahead = [
        'nitido_autobackup_20300101_090000.zip',
        'nitido_autobackup_20300108_090000.zip',
      ];
      for (final name in ahead) {
        File(path.join(folder.path, name)).writeAsStringSync('ahead');
      }
      await appData.setItem(AppDataKey.autoBackupSavedCopies, ahead.join('\n'));

      final mine = [for (var i = 0; i < 3; i++) await copy()];

      expect(names(), [...mine]..sort());
    });

    for (final (fault, error) in [
      (_Fault.noSpace, AutoBackupError.failed),
      (_Fault.truncated, AutoBackupError.incomplete),
    ]) {
      test('that is not written completely deletes no old one: '
          '${fault.name}', () async {
        await turnOn(keep: 3);
        final old = await addOwnCopies(4);
        service.openFolder = (location) => _FaultyFolder(location, fault);

        await expectLater(service.backupNow(), throwsA(anything));

        expect(names(), old);
        for (final (i, name) in old.indexed) {
          expect(
            File(path.join(folder.path, name)).readAsStringSync(),
            'old copy ${i + 1}',
          );
        }
        expect(service.lastError, error);
        expect(service.lastBackupDate, isNull);
        expect(appStateData[AppDataKey.lastBackupTransactionCount], isNull);
      });
    }

    test('without its folder says so', () async {
      await turnOn();
      final missing = path.join(folder.path, 'deleted');
      await settings.setItem(SettingKey.autoBackupFolder, missing);

      await expectLater(
        service.backupNow(),
        throwsA(isA<AutoBackupException>()),
      );

      expect(service.lastError, AutoBackupError.folderUnavailable);
      expect(Directory(missing).existsSync(), isFalse);
    });

    test('without transactions deletes no old one', () async {
      await turnOn(keep: 3);
      await db.delete(db.transactions).go();
      final old = await addOwnCopies(4);

      await service.backupNow();

      expect(names(), [...old, newCopy(old)]..sort());
    });

    test('that can not be restored is not saved, and deletes no old '
        'one', () async {
      await turnOn(keep: 3);
      final old = await addOwnCopies(3);
      // Without its version, the database of the copy can not be read
      await db.customStatement(
        "DELETE FROM appData WHERE appDataKey = 'dbVersion'",
      );
      addTearDown(
        () => db.customStatement(
          "INSERT INTO appData VALUES ('dbVersion', ?)",
          ['${db.schemaVersion}'],
        ),
      );

      await expectLater(
        service.backupNow(),
        throwsA(isA<InvalidBackupException>()),
      );

      expect(names(), old);
      expect(service.lastError, AutoBackupError.failed);
    });

    test('without the photo of a receipt is saved and says so, and the last '
        'one that had it is kept', () async {
      final documents = (await getApplicationDocumentsDirectory()).path;
      final photo = File(
        path.join(documents, 'attachments', 'transaction', 'receipt.jpg'),
      )..createSync(recursive: true);
      photo.writeAsBytesSync([1, 2, 3]);
      await db
          .into(db.attachments)
          .insert(
            AttachmentsCompanion.insert(
              id: 'receipt',
              ownerType: 'transaction',
              ownerId: 't1',
              localPath: 'attachments/transaction/receipt.jpg',
              mimeType: 'image/jpeg',
              sizeBytes: 3,
            ),
          );
      addTearDown(() => db.delete(db.attachments).go());
      await turnOn(keep: 3);
      final complete = await copy();
      expect(service.lastError, isNull);

      // Lost by the phone, but the data still has the receipt
      photo.deleteSync();
      final incomplete = [for (var i = 0; i < 4; i++) await copy()];

      expect(service.lastError, AutoBackupError.missingFiles);
      expect(names(), [complete, ...incomplete.skip(1)]..sort());

      // Once complete again, the old one is rotated as the others
      photo.writeAsBytesSync([1, 2, 3]);
      final fixed = await copy();

      expect(service.lastError, isNull);
      expect(names(), [...incomplete.skip(2), fixed]..sort());
    });

    test('does not overwrite one of the same second', () async {
      await turnOn(keep: 10);
      final now = DateTime.now();
      final taken = [
        for (var i = 0; i < 5; i++)
          AutoBackupLogic.fileName(now.add(Duration(seconds: i))),
      ];
      for (final name in taken) {
        File(path.join(folder.path, name)).writeAsStringSync('taken');
      }

      await service.backupNow();

      expect(newCopy(taken), matches(AutoBackupLogic.fileNamePattern));
      for (final name in taken) {
        expect(File(path.join(folder.path, name)).readAsStringSync(), 'taken');
      }
    });
  });

  group('runs by itself', () {
    test('only when it is on, after the onboarding and when due', () async {
      await settings.setItem(SettingKey.autoBackupFolder, folder.path);
      await service.runIfDue();
      expect(names(), isEmpty);

      await settings.setItem(SettingKey.autoBackupEnabled, '1');
      await appData.setItem(AppDataKey.onboarded, null);
      await service.runIfDue();
      expect(names(), isEmpty);

      await appData.setItem(AppDataKey.onboarded, '1');
      await appData.setItem(
        AppDataKey.autoBackupLastDate,
        DateTime.now().subtract(const Duration(days: 6)).toIso8601String(),
      );
      await service.runIfDue();
      expect(names(), isEmpty);

      await appData.setItem(
        AppDataKey.autoBackupLastDate,
        DateTime.now().subtract(const Duration(days: 8)).toIso8601String(),
      );
      await service.runIfDue();
      expect(names(), hasLength(1));
    });

    test('after a failure, not until the app is opened again', () async {
      await turnOn();
      service.openFolder = (location) =>
          _FaultyFolder(location, _Fault.noSpace);
      await service.runIfDue();
      expect(service.lastError, AutoBackupError.failed);

      service.openFolder = BackupFolder.new;
      await service.runIfDue();
      expect(names(), isEmpty);

      // As when the app is opened again
      service.resetForTesting();
      await service.runIfDue();
      expect(names(), hasLength(1));
      expect(service.lastError, isNull);
    });

    test('when the app starts and when it goes to the background', () async {
      await turnOn();
      final binding = TestWidgetsFlutterBinding.instance;

      /// Goes to the background and comes back
      Future<void> goToBackground() async {
        for (final state in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          binding.handleAppLifecycleStateChanged(state);
        }
        await service.withoutBackups(() async {});
      }

      service.start();
      await service.withoutBackups(() async {});
      expect(names(), hasLength(1));

      await goToBackground();
      expect(names(), hasLength(1));

      await appData.setItem(
        AppDataKey.autoBackupLastDate,
        DateTime.now().subtract(const Duration(days: 8)).toIso8601String(),
      );
      await goToBackground();
      expect(names(), hasLength(2));
    });

    test('waits while the data is replaced or deleted', () async {
      await turnOn();
      final replaced = Completer<void>();
      final replacing = service.withoutBackups(() => replaced.future);

      final copy = service.backupNow();
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(names(), isEmpty);

      replaced.complete();
      await replacing;
      await copy;
      expect(names(), hasLength(1));
    });
  });

  test('a restore turns them off, and undoing it brings them back', () async {
    await turnOn();
    final old = addOtherCopies(2);
    final backup = await export();
    await addTransaction('t2', -1, account: 'account');
    selectFile(backup.path);

    expect(await BackupDatabaseService().importDatabase(), isTrue);

    expect(service.isEnabled, isFalse);
    expect(service.folder, isNull);
    expect(service.turnedOffByRestore, isTrue);
    expect(names(), old);
    // The restored file is a copy that the user has
    expect(appStateData[AppDataKey.lastBackupTransactionCount], '1');
    await service.runIfDue();
    expect(names(), old);

    await BackupDatabaseService().undoLastRestore();

    expect(service.isEnabled, isTrue);
    expect(service.folder, folder.path);
  });

  test('after a restore, the copies saved before it are not rotated '
      'away', () async {
    await turnOn(keep: 3);
    final before = [for (var i = 0; i < 3; i++) await copy()];
    // The last one, that knows about the two before it
    selectFile(path.join(folder.path, before.last));
    expect(await BackupDatabaseService().importDatabase(), isTrue);

    await turnOn(keep: 3);
    for (var i = 0; i < 4; i++) {
      await service.backupNow();
    }

    expect(names(), containsAll(before));
    expect(names(), hasLength(6));
  });

  test('undoing a restore keeps the copies that the user turned on after '
      'it', () async {
    final backup = await export();
    selectFile(backup.path);
    await turnOn();
    expect(await BackupDatabaseService().importDatabase(), isTrue);

    // In another folder than before the restore
    final other = Directory(path.join(folder.path, 'other'))..createSync();
    await turnOn();
    await settings.setItem(SettingKey.autoBackupFolder, other.path);
    await service.backupNow();

    await BackupDatabaseService().undoLastRestore();

    expect(service.isEnabled, isTrue);
    expect(service.folder, other.path);
    // The data that came back is not the one of the last copy
    expect(service.lastBackupDate, isNull);
  });

  test('the data is not replaced while a copy is being saved', () async {
    final backup = await export();
    await addTransaction('t2', -1, account: 'account');

    Future<List<String>> transactions() async =>
        [for (final row in await db.select(db.transactions).get()) row.id]
          ..sort();

    /// Starts a copy that stops in the middle of the writing
    Future<(HeldBackupFolder, Future<void>)> startCopy() async {
      await turnOn();
      final held = HeldBackupFolder(folder.path);
      addTearDown(() {
        if (!held.resume.isCompleted) held.resume.complete();
      });
      service.openFolder = (_) => held;
      final saving = service.backupNow();
      await held.writing.future;
      return (held, saving);
    }

    var (held, saving) = await startCopy();
    selectFile(backup.path);
    final restoring = BackupDatabaseService().importDatabase();
    // More than enough for a restore that does not wait
    await Future<void>.delayed(const Duration(seconds: 2));
    expect(await transactions(), ['t1', 't2']);

    held.resume.complete();
    await saving;
    expect(await restoring, isTrue);
    expect(await transactions(), ['t1']);

    (held, saving) = await startCopy();
    final undoing = BackupDatabaseService().undoLastRestore();
    await Future<void>.delayed(const Duration(seconds: 2));
    expect(await transactions(), ['t1']);

    held.resume.complete();
    await saving;
    await undoing;
    expect(await transactions(), ['t1', 't2']);
  });

  group('in Android, through the Storage Access Framework', () {
    late FakeBackupSaf saf;

    setUp(() async {
      saf = FakeBackupSaf()..install();
      service.openFolder = SafBackupFolder.new;
      service.askForFolder = () => BackupFolder.pick();
      await settings.setItem(
        SettingKey.autoBackupFolder,
        FakeBackupSaf.folderUri,
      );
      await settings.setItem(SettingKey.autoBackupKeep, '3');
    });

    test('saves the copy and deletes the oldest ones that it saved', () async {
      final mine = [
        for (var i = 1; i <= 3; i++) 'nitido_autobackup_2026010${i}_090000.zip',
      ];
      // Of another phone
      const other = 'nitido_autobackup_20251201_090000.zip';
      for (final name in [...mine, other, 'photo.jpg']) {
        saf.files[name] = [0];
      }
      await appData.setItem(AppDataKey.autoBackupSavedCopies, mine.join('\n'));
      final before = saf.files.keys.toSet();

      await service.backupNow();

      final created = saf.files.keys.singleWhere(
        (name) => !before.contains(name),
      );
      expect(created, matches(AutoBackupLogic.fileNamePattern));
      expect(
        saf.files.keys.toList()..sort(),
        [created, ...mine.skip(1), other, 'photo.jpg']..sort(),
      );
      expect(await service.folderName(), 'Copias');
    });

    test('a write that fails leaves nothing in the folder', () async {
      final source = File(path.join(folder.path, 'source'))
        ..writeAsStringSync('a copy of the data');
      saf.files['nitido-20260101-090000.zip'] = [1];
      saf.failsToWrite = true;
      final destination = SafBackupFolder(FakeBackupSaf.folderUri);

      await expectLater(
        destination.write(source, 'nitido-20260102-090000.zip'),
        throwsA(isA<PlatformException>()),
      );
      expect(saf.files.keys, ['nitido-20260101-090000.zip']);

      // Never a file that was already there
      await expectLater(
        destination.write(source, 'nitido-20260101-090000.zip'),
        throwsA(isA<PlatformException>()),
      );
      expect(saf.files['nitido-20260101-090000.zip'], [1]);
    });

    test('says when the permission was lost', () async {
      saf.hasPermission = false;

      await expectLater(
        service.backupNow(),
        throwsA(isA<AutoBackupException>()),
      );

      expect(service.lastError, AutoBackupError.folderUnavailable);
      expect(saf.files, isEmpty);
    });

    test('says when the folder was deleted', () async {
      saf.exists = false;

      await expectLater(
        service.backupNow(),
        throwsA(isA<AutoBackupException>()),
      );

      expect(service.lastError, AutoBackupError.folderUnavailable);
      expect(await service.folderName(), 'primary:Copias');
    });
  });
}
