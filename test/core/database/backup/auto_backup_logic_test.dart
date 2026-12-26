import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/auto_backup_logic.dart';

void main() {
  group('isDue', () {
    final now = DateTime(2026, 12, 10, 12);

    test('is due when there is no previous copy', () {
      expect(AutoBackupLogic.isDue(lastBackup: null, now: now), isTrue);
    });

    test('is not due before a week, and due after exactly a week', () {
      bool isDue(Duration elapsed) => AutoBackupLogic.isDue(
        lastBackup: now.subtract(elapsed),
        now: now,
      );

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
    final backups = [
      'nitido_autobackup_20261101_090000.zip',
      'nitido_autobackup_20261108_090000.zip',
      'nitido_autobackup_20261115_090000.zip',
      'nitido_autobackup_20261122_090000.zip',
    ];

    test('deletes the oldest ones, keeping the newest', () {
      expect(
        AutoBackupLogic.backupsToDelete(backups, 3, justSaved: backups.last),
        ['nitido_autobackup_20261101_090000.zip'],
      );
    });

    test('deletes nothing if there are not more than the ones to keep', () {
      for (final keep in [4, 10]) {
        expect(
          AutoBackupLogic.backupsToDelete(
            backups,
            keep,
            justSaved: backups.last,
          ),
          isEmpty,
        );
      }
    });

    test('never deletes the one just saved, even with the clock moved back', () {
      // The phone says it is 2025: its name sorts before all the others
      const justSaved = 'nitido_autobackup_20250101_090000.zip';

      expect(
        AutoBackupLogic.backupsToDelete(
          [...backups, justSaved],
          3,
          justSaved: justSaved,
        ),
        [
          'nitido_autobackup_20261108_090000.zip',
          'nitido_autobackup_20261101_090000.zip',
        ],
      );
    });

    test('never deletes files that the app did not create', () {
      final names = [
        ...backups.reversed,
        'nitido_autobackup_20261101_090000.zip.part',
        'nitido_autobackup_renamed.zip',
        'nitido_autobackup_20261101_090000 (1).zip',
        'nitido-20200101-100000.zip',
        'nitido_autobackup_20200101_100000.db',
        'photo.jpg',
      ];

      expect(
        AutoBackupLogic.backupsToDelete(names, 1, justSaved: backups.last),
        [
          'nitido_autobackup_20261115_090000.zip',
          'nitido_autobackup_20261108_090000.zip',
          'nitido_autobackup_20261101_090000.zip',
        ],
      );
    });

    test('always keeps the one just saved', () {
      expect(
        AutoBackupLogic.backupsToDelete(backups, 0, justSaved: backups.last),
        hasLength(3),
      );
    });
  });

  group('needsReminder', () {
    final now = DateTime(2026, 12, 10);

    bool needs({
      int currentCount = 100,
      int? countAtLastBackup = 0,
      bool hasAccounts = true,
      DateTime? snoozedUntil,
    }) => AutoBackupLogic.needsReminder(
      currentCount: currentCount,
      countAtLastBackup: countAtLastBackup,
      hasAccounts: hasAccounts,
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

    test('is not needed without accounts or transactions', () {
      expect(needs(hasAccounts: false), isFalse);
      expect(needs(currentCount: 0, countAtLastBackup: 80), isFalse);
    });

    test('is not needed while it is snoozed', () {
      expect(needs(snoozedUntil: now.add(const Duration(days: 1))), isFalse);
      expect(needs(snoozedUntil: now.subtract(const Duration(days: 1))), isTrue);
    });
  });
}
