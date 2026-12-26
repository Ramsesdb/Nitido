import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:nitido/core/database/backup/auto_backup_logic.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/backup/backup_folder.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/auto_import/background/local_notification_service.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Why an automatic copy could not be saved
enum AutoBackupError {
  /// The folder does not exist anymore, or the permission over it was lost
  folderUnavailable,

  /// The file was not completely written, for example with no space left
  incomplete,

  failed,

  /// The copy was saved, but some files attached to the data are not in the
  /// phone, so it lacks them
  missingFiles,
}

class AutoBackupException implements Exception {
  const AutoBackupException(this.error);

  final AutoBackupError error;

  @override
  String toString() => 'AutoBackupException: ${error.name}';
}

/// Saves copies of the data in a folder that the user selected, keeping only
/// the latest ones. They have the same format as the exported ones.
///
/// There is no background execution: it is checked when the app starts and when
/// it goes to the background.
class AutoBackupService {
  AutoBackupService._();
  static final AutoBackupService instance = AutoBackupService._();

  @visibleForTesting
  BackupFolder Function(String location) openFolder = BackupFolder.new;

  @visibleForTesting
  Future<String?> Function() askForFolder = BackupFolder.pick;

  AppLifecycleListener? _lifecycle;
  bool _failedThisSession = false;
  Future<void>? _running;

  /// Whether the last restore turned the copies off, to tell it to the user
  bool turnedOffByRestore = false;

  bool get isEnabled => appStateSettings[SettingKey.autoBackupEnabled] == '1';

  String? get folder => appStateSettings[SettingKey.autoBackupFolder];

  AutoBackupFrequency get frequency => AutoBackupFrequency.fromSetting(
    appStateSettings[SettingKey.autoBackupFrequency],
  );

  int get keep =>
      int.tryParse(appStateSettings[SettingKey.autoBackupKeep] ?? '') ??
      AutoBackupLogic.defaultKeep;

  DateTime? get lastBackupDate =>
      DateTime.tryParse(appStateData[AppDataKey.autoBackupLastDate] ?? '');

  /// The copies that this installation saved, from the oldest to the newest
  List<String> get _savedCopies =>
      appStateData[AppDataKey.autoBackupSavedCopies]?.split('\n') ?? const [];

  /// Why the last copy failed or what it lacks, or null if it is complete
  AutoBackupError? get lastError => AutoBackupError.values
      .asNameMap()[appStateData[AppDataKey.autoBackupLastError]];

  /// What to say before deleting the data, if the copies are on
  String? get deletionNotice =>
      isEnabled ? t.backup.auto.deletion_notice : null;

  /// Checks from now on, and right now, whether a copy is needed
  void start() {
    if (_lifecycle != null) return;

    // `hidden` is reached when the app goes to the background
    _lifecycle = AppLifecycleListener(onHide: () => unawaited(runIfDue()));
    unawaited(runIfDue());
  }

  /// Saves a copy if the automatic ones are on and the last one is old enough.
  /// After a failure it does not try again until the app is opened again.
  Future<void> runIfDue() => _exclusively(() async {
    final location = folder;
    if (!isEnabled || location == null || _failedThisSession) return;

    // Until the onboarding ends there is nothing of the user to save
    if (appStateData[AppDataKey.onboarded] != '1') return;

    if (!AutoBackupLogic.isDue(
      lastBackup: lastBackupDate,
      now: DateTime.now(),
      frequency: frequency,
    )) {
      return;
    }

    try {
      await _backup(location);
    } catch (_) {
      _failedThisSession = true;

      try {
        await LocalNotificationService.instance.showBackupFailedNotification();
      } catch (e) {
        Logger.printDebug('Can not show the failed backup: $e');
      }
    }
  });

  /// Saves a copy right now in the [folder]. Throws if it can not.
  Future<void> backupNow() => _exclusively(() async {
    final location = folder;
    if (location == null) {
      throw const AutoBackupException(AutoBackupError.folderUnavailable);
    }

    await _backup(location);
  });

  /// Runs [action], that replaces or deletes the data, without saving copies
  /// meanwhile
  Future<T> withoutBackups<T>(Future<T> Function() action) =>
      _exclusively(action);

  /// Asks the user for the folder of the copies. Returns false if canceled.
  Future<bool> pickFolder() async {
    final picked = await askForFolder();
    if (picked == null) return false;

    final previous = folder;
    await UserSettingService.instance.setItem(
      SettingKey.autoBackupFolder,
      picked,
    );
    if (previous != null && previous != picked) {
      // After the copy that could be saving in it
      await _exclusively(() => releaseFolder(previous));
    }

    return true;
  }

  /// Gives back the permission over [location], if it can
  Future<void> releaseFolder(String location) async {
    try {
      await openFolder(location).release();
    } catch (e) {
      Logger.printDebug('Can not release the backup folder: $e');
    }
  }

  /// Readable name of the [folder]
  Future<String?> folderName() async {
    final location = folder;
    if (location == null) return null;

    try {
      return await openFolder(location).displayName();
    } catch (_) {
      return Uri.decodeComponent(location.split('/').last);
    }
  }

  /// The folder and its permission are of this device, not of the restored
  /// data: the user has to select them again. The settings must be reloaded
  /// from the restored database. [wasEnabled] is what they said before.
  Future<void> resetAfterRestore({required bool wasEnabled}) async {
    turnedOffByRestore = wasEnabled || isEnabled;
    _failedThisSession = false;

    final appData = AppDataService.instance;
    // First: the copies that the restored data knows about must never be
    // rotated away by the ones saved from now on
    await appData.setItem(AppDataKey.autoBackupSavedCopies, null);
    await appData.setItem(AppDataKey.autoBackupCompleteCopy, null);
    await appData.setItem(AppDataKey.autoBackupLastDate, null);
    await appData.setItem(AppDataKey.autoBackupLastError, null);

    final settings = UserSettingService.instance;
    await settings.setItem(SettingKey.autoBackupEnabled, '0');
    await settings.setItem(SettingKey.autoBackupFolder, null);
  }

  /// The copies that were on before undoing a restore stay on, in [location]:
  /// both are of this phone, not of the data. The last copy is not of the data
  /// that comes back, so one is due.
  Future<void> keepOn(String location) async {
    final settings = UserSettingService.instance;
    await settings.setItem(SettingKey.autoBackupFolder, location);
    await settings.setItem(SettingKey.autoBackupEnabled, '1');

    final appData = AppDataService.instance;
    await appData.setItem(AppDataKey.autoBackupLastDate, null);
    await appData.setItem(AppDataKey.autoBackupLastError, null);
  }

  Future<void> _backup(String location) async {
    final appData = AppDataService.instance;
    final backups = BackupDatabaseService();

    try {
      final destination = openFolder(location);
      if (!await destination.isAvailable()) {
        throw const AutoBackupException(AutoBackupError.folderUnavailable);
      }

      final isComplete = await backups.withBackupFile((zip) async {
        // Nothing is deleted before knowing that the new copy can be restored
        final content = await backups.verifyBackup(zip);
        final saved = await _save(destination, zip);
        final isComplete = content.missingFiles == 0;

        await _rotate(
          destination,
          saved,
          hasData: content.transactions > 0,
          isComplete: isComplete,
        );
        return isComplete;
      });

      await backups.recordBackupDone();
      await appData.setItem(
        AppDataKey.autoBackupLastDate,
        DateTime.now().toIso8601String(),
      );
      await appData.setItem(
        AppDataKey.autoBackupLastError,
        isComplete ? null : AutoBackupError.missingFiles.name,
      );
      _failedThisSession = false;
    } catch (e, stack) {
      if (e is! AutoBackupException) {
        Logger.recordError(e, stack, reason: 'An automatic backup failed');
      }

      await appData.setItem(
        AppDataKey.autoBackupLastError,
        (e is AutoBackupException ? e.error : AutoBackupError.failed).name,
      );

      rethrow;
    }
  }

  /// Writes [zip] in [destination] and returns the name of the copy. Until it is
  /// completely written it has another name, so one that was interrupted is
  /// never taken as a copy.
  Future<String> _save(BackupFolder destination, File zip) async {
    // Left by the ones that were interrupted
    await _deletePartials(destination);

    final names = {for (final file in await destination.list()) file.name};
    var date = DateTime.now();
    while (names.contains(AutoBackupLogic.fileName(date))) {
      date = date.add(const Duration(seconds: 1));
    }
    final name = AutoBackupLogic.fileName(date);

    try {
      final partial = await destination.write(
        zip,
        '$name${AutoBackupLogic.partialSuffix}',
      );
      if (partial.size != await zip.length()) {
        throw const AutoBackupException(AutoBackupError.incomplete);
      }
      return (await destination.rename(partial, name)).name;
    } catch (_) {
      await _deletePartials(destination);
      rethrow;
    }
  }

  /// Adds [saved] to the copies of this installation, and deletes the ones that
  /// are too many. The rest of the folder is never touched: it can have copies
  /// of the data before it was deleted or restored, or of another phone.
  Future<void> _rotate(
    BackupFolder destination,
    String saved, {
    required bool hasData,
    required bool isComplete,
  }) async {
    final appData = AppDataService.instance;
    final mine = [..._savedCopies.where((name) => name != saved), saved];

    // One without transactions does not replace the ones that have
    if (hasData) {
      // The newest with all the attached files is kept: the next ones may lack
      // some
      if (isComplete) {
        await appData.setItem(AppDataKey.autoBackupCompleteCopy, saved);
      }

      try {
        final files = {
          for (final file in await destination.list()) file.name: file,
        };

        for (final old in AutoBackupLogic.backupsToDelete(
          // The ones deleted by hand, or of another folder, do not count
          [
            for (final name in mine)
              if (name == saved || files.containsKey(name)) name,
          ],
          keep,
          complete: appStateData[AppDataKey.autoBackupCompleteCopy],
        )) {
          if (await _tryDelete(destination, files[old]!)) mine.remove(old);
        }
      } catch (e) {
        // The new copy is saved, what matters
        Logger.printDebug('Can not list the old backups: $e');
      }
    }

    await appData.setItem(AppDataKey.autoBackupSavedCopies, mine.join('\n'));
  }

  Future<void> _deletePartials(BackupFolder destination) async {
    try {
      for (final file in await destination.list()) {
        if (AutoBackupLogic.isPartial(file.name)) {
          await _tryDelete(destination, file);
        }
      }
    } catch (e) {
      Logger.printDebug('Can not list the partial backups: $e');
    }
  }

  /// Returns false if the file is still there
  Future<bool> _tryDelete(BackupFolder destination, BackupFile file) async {
    try {
      await destination.delete(file);
      return true;
    } catch (e) {
      Logger.printDebug('Can not delete a backup: $e');
      return false;
    }
  }

  /// Runs one operation at a time
  Future<T> _exclusively<T>(Future<T> Function() action) async {
    while (_running != null) {
      await _running;
    }

    final done = Completer<void>();
    _running = done.future;

    try {
      return await action();
    } finally {
      _running = null;
      done.complete();
    }
  }

  /// Forgets what happened in this session, for the tests
  @visibleForTesting
  void resetForTesting() {
    _lifecycle?.dispose();
    _lifecycle = null;
    _failedThisSession = false;
    turnedOffByRestore = false;
    openFolder = BackupFolder.new;
    askForFolder = BackupFolder.pick;
  }
}
