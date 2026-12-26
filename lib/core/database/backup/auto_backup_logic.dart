import 'dart:math';

/// How often the automatic copies are made
enum AutoBackupFrequency {
  weekly(Duration(days: 7)),
  monthly(Duration(days: 30));

  const AutoBackupFrequency(this.interval);

  final Duration interval;

  /// The one saved in the settings, weekly if there is none
  static AutoBackupFrequency fromSetting(String? value) => values.firstWhere(
    (frequency) => frequency.name == value,
    orElse: () => weekly,
  );
}

/// Rules of the automatic copies and of the backup reminder, apart from the
/// files so they can be tested.
abstract final class AutoBackupLogic {
  static const filePrefix = 'nitido_autobackup_';

  /// Only the files that match it are ever deleted by the rotation
  static final fileNamePattern = RegExp(
    r'^nitido_autobackup_\d{8}_\d{6}\.zip$',
  );

  /// A copy has this suffix until it is completely written
  static const partialSuffix = '.part';

  static const keepOptions = [3, 5, 10];
  static const defaultKeep = 5;

  /// Changes without a backup from which the reminder is shown
  static const reminderThreshold = 50;

  /// How long the reminder is hidden when the user says so
  static const reminderSnooze = Duration(days: 7);

  static String fileName(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');

    return '$filePrefix${date.year.toString().padLeft(4, '0')}'
        '${two(date.month)}${two(date.day)}_'
        '${two(date.hour)}${two(date.minute)}${two(date.second)}.zip';
  }

  /// Whether the file is a copy that was not completely written
  static bool isPartial(String name) =>
      name.startsWith(filePrefix) && name.endsWith(partialSuffix);

  /// Whether a new copy is needed. A [lastBackup] in the future means that the
  /// clock was moved back, so a new one is made anyway.
  static bool isDue({
    required DateTime? lastBackup,
    required DateTime now,
    AutoBackupFrequency frequency = AutoBackupFrequency.weekly,
  }) =>
      lastBackup == null ||
      now.isBefore(lastBackup) ||
      now.difference(lastBackup) >= frequency.interval;

  /// The copies to delete to keep the last [keep] of [saved], the ones that
  /// this installation saved, in the order in which it did: not by their date,
  /// that depends on the clock of the phone. The last one is never returned, nor
  /// [complete], the newest one with all the attached files.
  static List<String> backupsToDelete(
    List<String> saved,
    int keep, {
    String? complete,
  }) => [
    for (final name in saved.take(max(0, saved.length - max(keep, 1))))
      // Never another kind of file, whatever the list says
      if (name != complete && fileNamePattern.hasMatch(name)) name,
  ];

  /// Whether the reminder should be shown, given the transactions that the app
  /// had in the last backup and has now. Without transactions there is nothing
  /// to lose.
  static bool needsReminder({
    required int currentCount,
    required int? countAtLastBackup,
    required DateTime? snoozedUntil,
    required DateTime now,
  }) {
    if (currentCount == 0) return false;

    if (snoozedUntil != null && now.isBefore(snoozedUntil)) return false;

    return (currentCount - (countAtLastBackup ?? 0)).abs() >= reminderThreshold;
  }
}
