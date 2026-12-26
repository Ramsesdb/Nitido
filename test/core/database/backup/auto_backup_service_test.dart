import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/auto_backup_logic.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/backup/backup_folder.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:path/path.dart' as path;

import '../../../support/app_database.dart';
import '../../../support/fake_backup_saf.dart';
import '../../../support/file_picker.dart';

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

  /// The copies of previous weeks
  List<String> addOldCopies(int count) => [
    for (var i = 1; i <= count; i++)
      (File(
        path.join(folder.path, 'nitido_autobackup_2026010${i}_090000.zip'),
      )..writeAsStringSync('old copy $i')).uri.pathSegments.last,
  ];

  String newCopy(List<String> before) =>
      names().singleWhere((name) => !before.contains(name));

  group('a copy', () {
    test('is a zip that can be restored, and is recorded', () async {
      await turnOn();

      await service.backupNow();

      final name = names().single;
      expect(name, matches(AutoBackupLogic.fileNamePattern));
      final zip = File(path.join(folder.path, name));
      expect(await BackupDatabaseService().verifyBackup(zip), 1);
      expect(
        service.lastBackupDate!.difference(DateTime.now()).inMinutes.abs(),
        0,
      );
      expect(service.lastError, isNull);
      expect(appStateData[AppDataKey.lastBackupTransactionCount], '1');
    });

    test('keeps only the newest ones, and never deletes other files', () async {
      await turnOn(keep: 3);
      final old = addOldCopies(4);
      final others = ['nitido-20200101-100000.zip', 'photo.jpg'];
      for (final other in others) {
        File(path.join(folder.path, other)).writeAsStringSync('mine');
      }
      // Left by a copy that was interrupted
      final partial = 'nitido_autobackup_20260105_090000.zip.part';
      File(path.join(folder.path, partial)).writeAsStringSync('half');

      await service.backupNow();

      final created = newCopy([...old, ...others]);
      expect(names(), [...others, old[2], old[3], created]..sort());
    });

    for (final (fault, error) in [
      (_Fault.noSpace, AutoBackupError.failed),
      (_Fault.truncated, AutoBackupError.incomplete),
    ]) {
      test('that is not written completely deletes no old one: '
          '${fault.name}', () async {
        await turnOn(keep: 3);
        final old = addOldCopies(4);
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
      final old = addOldCopies(4);

      await service.backupNow();

      expect(names(), [...old, newCopy(old)]..sort());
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
    final old = addOldCopies(2);
    final exported = await Directory.systemTemp.createTemp('nitido_export_');
    addTearDown(() => exported.delete(recursive: true));
    final backup = await BackupDatabaseService().exportDatabaseFile(
      exported.path,
    );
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

    test('saves the copy and deletes the oldest ones', () async {
      for (var i = 1; i <= 3; i++) {
        saf.files['nitido_autobackup_2026010${i}_090000.zip'] = [i];
      }
      saf.files['photo.jpg'] = [0];

      await service.backupNow();

      final created = saf.files.keys.singleWhere(
        (name) =>
            !name.startsWith('nitido_autobackup_202601') && name != 'photo.jpg',
      );
      expect(created, matches(AutoBackupLogic.fileNamePattern));
      expect(
        saf.files.keys.toList()..sort(),
        [
          created,
          'nitido_autobackup_20260102_090000.zip',
          'nitido_autobackup_20260103_090000.zip',
          'photo.jpg',
        ]..sort(),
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
