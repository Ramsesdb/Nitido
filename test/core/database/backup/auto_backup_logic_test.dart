import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/auto_backup_logic.dart';

void main() {
  group('isDue', () {
    final now = DateTime(2026, 12, 10, 12);

    test('is due when there is no previous copy', () {
      expect(AutoBackupLogic.isDue(lastBackup: null, now: now), isTrue);
    });

    test('is not due before a week, and due after exactly a week', () {
      bool isDue(Duration elapsed) =>
          AutoBackupLogic.isDue(lastBackup: now.subtract(elapsed), now: now);

      expect(isDue(const Duration(days: 6, hours: 23)), isFalse);
      expect(isDue(const Duration(days: 7)), isTrue);
    });

    test('monthly waits for thirty days', () {
      bool isDue(Duration elapsed) => AutoBackupLogic.isDue(
        lastBackup: now.subtract(elapsed),
        now: now,
        frequency: AutoBackupFrequency.monthly,
      );

      expect(isDue(const Duration(days: 29, hours: 23)), isFalse);
      expect(isDue(const Duration(days: 30)), isTrue);
    });

    test('is due when the clock was moved back', () {
      final last = now.add(const Duration(hours: 1));

      expect(AutoBackupLogic.isDue(lastBackup: last, now: now), isTrue);
    });
  });

  test('the frequency of the settings defaults to weekly', () {
    expect(AutoBackupFrequency.fromSetting(null), AutoBackupFrequency.weekly);
    expect(AutoBackupFrequency.fromSetting('x'), AutoBackupFrequency.weekly);
    expect(
      AutoBackupFrequency.fromSetting('monthly'),
      AutoBackupFrequency.monthly,
    );
  });

  test('the names are the ones that the rotation looks for', () {
    final name = AutoBackupLogic.fileName(DateTime(2026, 1, 2, 3, 4, 5));

    expect(name, 'nitido_autobackup_20260102_030405.zip');
    expect(AutoBackupLogic.fileNamePattern.hasMatch(name), isTrue);
    expect(AutoBackupLogic.isPartial('$name.part'), isTrue);
    expect(AutoBackupLogic.isPartial(name), isFalse);
  });

  group('backupsToDelete', () {
    // In the order in which this installation saved them
    final backups = [
      'nitido_autobackup_20261101_090000.zip',
      'nitido_autobackup_20261108_090000.zip',
      'nitido_autobackup_20261115_090000.zip',
      'nitido_autobackup_20261122_090000.zip',
    ];

    test('deletes the ones saved first, keeping the last ones', () {
      expect(AutoBackupLogic.backupsToDelete(backups, 3), [backups.first]);
    });

    test('deletes nothing if there are not more than the ones to keep', () {
      for (final keep in [4, 10]) {
        expect(AutoBackupLogic.backupsToDelete(backups, keep), isEmpty);
      }
    });

    test('goes by the order in which they were saved, not by their date', () {
      // Saved while the clock of the phone was ahead, and then fixed
      const ahead = 'nitido_autobackup_20300101_090000.zip';
      expect(AutoBackupLogic.backupsToDelete([ahead, ...backups], 4), [ahead]);

      // The last one, saved after the clock was moved back
      const back = 'nitido_autobackup_20250101_090000.zip';
      expect(AutoBackupLogic.backupsToDelete([...backups, back], 4), [
        backups.first,
      ]);
    });

    test('never deletes the newest one with all the files', () {
      expect(
        AutoBackupLogic.backupsToDelete(backups, 2, complete: backups.first),
        [backups[1]],
      );
    });

    test('never deletes other kinds of files', () {
      final names = [
        'nitido_autobackup_20261101_090000.zip.part',
        'nitido_autobackup_renamed.zip',
        'nitido_autobackup_20261101_090000 (1).zip',
        'nitido-20200101-100000.zip',
        'nitido_autobackup_20200101_100000.db',
        'photo.jpg',
        ...backups,
      ];

      expect(AutoBackupLogic.backupsToDelete(names, 1), backups.take(3));
    });

    test('always keeps the last one', () {
      expect(AutoBackupLogic.backupsToDelete(backups, 0), hasLength(3));
    });
  });

  group('needsReminder', () {
    final now = DateTime(2026, 12, 10);

    bool needs({
      int currentCount = 100,
      int? countAtLastBackup = 0,
      DateTime? snoozedUntil,
    }) => AutoBackupLogic.needsReminder(
      currentCount: currentCount,
      countAtLastBackup: countAtLastBackup,
      snoozedUntil: snoozedUntil,
      now: now,
    );

    test('is needed from 50 changes', () {
      expect(needs(currentCount: 49), isFalse);
      expect(needs(currentCount: 50), isTrue);
    });

    test('counts the changes since the last backup, in any direction', () {
      expect(needs(currentCount: 130, countAtLastBackup: 100), isFalse);
      expect(needs(currentCount: 150, countAtLastBackup: 100), isTrue);
      expect(needs(currentCount: 20, countAtLastBackup: 100), isTrue);
    });

    test('who never made a backup starts counting from zero', () {
      expect(needs(currentCount: 60, countAtLastBackup: null), isTrue);
    });

    test('is not needed without transactions', () {
      expect(needs(currentCount: 0, countAtLastBackup: 80), isFalse);
    });

    test('is not needed while it is snoozed', () {
      expect(needs(snoozedUntil: now.add(const Duration(days: 1))), isFalse);
      expect(
        needs(snoozedUntil: now.subtract(const Duration(days: 1))),
        isTrue,
      );
    });
  });
}
