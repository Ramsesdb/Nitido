import 'package:flutter/material.dart';
import 'package:nitido/app/auth/session_dialogs.dart';
import 'package:nitido/app/auth/session_service.dart';
import 'package:nitido/app/settings/pages/backup/sync_result_message.dart';
import 'package:nitido/app/settings/widgets/pin_modal.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/database/utils/app_reset.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/presentation/widgets/loading_overlay.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Replaces the data of the app with the backup that the user picks. Returns
/// whether it was replaced.
Future<bool> restoreBackup(BuildContext context) {
  final t = Translations.of(context).backup.import;

  return _replaceData(
    context,
    title: t.restore_backup_warn_title,
    warning: t.restore_backup_warn_description,
    action: () => BackupDatabaseService().importDatabase(
      confirmIncomplete: () => _confirmIncomplete(context),
    ),
  );
}

/// Asks before restoring a file that may lack the last changes.
Future<bool> _confirmIncomplete(BuildContext context) async {
  if (!context.mounted) return false;

  final t = Translations.of(context);
  final confirmed = await confirmDialog(
    context,
    icon: Icons.warning_rounded,
    dialogTitle: t.backup.import.incomplete_title,
    contentParagraphs: [Text(t.backup.import.incomplete_message)],
    confirmationText: t.ui_actions.continue_text,
    showCancelButton: true,
  );
  return confirmed == true;
}

/// Goes back to the data that the app had before the last restore. Returns
/// whether it was replaced.
Future<bool> undoLastRestore(BuildContext context) {
  final t = Translations.of(context).backup.import;

  return _replaceData(
    context,
    title: t.undo_restore,
    warning: t.undo_restore_warn,
    action: () async {
      await BackupDatabaseService().undoLastRestore();
      return true;
    },
  );
}

/// Goes back to the data that the app had before a restore that failed, when
/// [undoLastRestore] gives another. Returns whether it was replaced.
Future<bool> recoverFailedRestore(BuildContext context) {
  final t = Translations.of(context).backup.import;

  return _replaceData(
    context,
    title: t.recover_failed_restore,
    warning: t.recover_failed_restore_warn,
    action: () async {
      await BackupDatabaseService().recoverFailedRestore();
      return true;
    },
  );
}

/// The [action] returns `false` if the user did not pick any file, and `null`
/// if the user does not want to restore the one picked.
Future<bool> _replaceData(
  BuildContext context, {
  required String title,
  required String warning,
  required Future<bool?> Function() action,
}) async {
  final t = Translations.of(context).backup;

  final confirmed = await confirmDialog(
    context,
    icon: Icons.warning_rounded,
    dialogTitle: title,
    contentParagraphs: [Text(warning)],
    showCancelButton: true,
  );
  if (confirmed != true || !context.mounted) return false;

  // It can show what the Hidden Mode hides, or turn it off: it asks for the
  // PIN, as the export does
  if (HiddenModeService.instance.isLocked &&
      !await showUnlockPinModal(context)) {
    return false;
  }
  if (!context.mounted) return false;

  final autoBackup = AutoBackupService.instance;
  autoBackup.turnedOffByRestore = false;
  bool isSyncOff() => appStateSettings[SettingKey.firebaseSyncEnabled] == '0';
  final wasSyncOff = isSyncOff();
  var isClean = true;
  var isReplaced = false;

  final loadingOverlay = LoadingOverlay.of(context)..show();
  try {
    // A reset may have left something to delete. It goes now: later it would
    // take with it what the backup brings
    isClean = await finishReset(isLastTry: true);

    final result = await action();
    isReplaced = result == true;
    if (result == false) {
      NitidoSnackbar.info(SnackbarParams(t.no_file_selected));
    }
  } catch (e) {
    NitidoSnackbar.error(SnackbarParams.fromError(e));
  } finally {
    loadingOverlay.hide();
  }

  if (!isClean && context.mounted) {
    final data = Translations.of(context).more.data;
    await confirmDialog(
      context,
      dialogTitle: data.delete_all_incomplete_title,
      contentParagraphs: [Text(data.delete_all_incomplete)],
    );
  }
  if (!isReplaced) return false;

  bool isHiddenModeOn() =>
      appStateSettings[SettingKey.hiddenModeEnabled] == '1';

  // The PIN is not in the backup. Without it, the hidden mode is turned off.
  final hadHiddenMode = isHiddenModeOn();
  await HiddenModeService.instance.init();

  // What the restore changed, that the user has to know
  final changes = [
    if (hadHiddenMode && !isHiddenModeOn()) t.import.hidden_mode_lost,
    if (autoBackup.turnedOffByRestore) t.auto.off_after_restore,
    // Undoing can turn it on again, and then what the user writes is uploaded
    if (wasSyncOff &&
        !isSyncOff() &&
        SessionService.instance.sync.currentUserId != null)
      t.import.sync_on_again,
  ];

  if (changes.isNotEmpty && context.mounted) {
    await confirmDialog(
      context,
      dialogTitle: t.import.success,
      contentParagraphs: [for (final text in changes) Text(text)],
    );
  } else {
    NitidoSnackbar.success(SnackbarParams(t.import.success));
  }

  return true;
}

/// After restoring a backup, asks the user to choose between it and the cloud.
/// Until then, nothing is synchronized. It does nothing if the synchronization
/// does not wait for it: without a session, turned off, or if the data is the
/// one of the last synchronization.
Future<void> askAboutCloudAfterRestoring(BuildContext context) async {
  final sync = SessionService.instance.sync;
  if (!await sync.isWaitingForChoice()) return;

  final owner = await sync.ownerUid;
  final isOwner = owner == sync.currentUserId;
  if (!context.mounted) return;

  final t = Translations.of(context);
  final choice = await showChoiceDialog<Future<SyncResult> Function()>(
    context,
    title: t.backup.sync.restored_title,
    message: isOwner
        ? t.backup.sync.restored_message
        : owner == null
        ? t.backup.sync.restored_unknown_owner(
            email: sync.currentUserEmail ?? '',
          )
        : t.backup.sync.restored_other_owner(
            email: sync.currentUserEmail ?? '',
          ),
    cancelText: t.backup.sync.not_now,
    // It comes right after the notice that the restore worked
    answersAfter: confirmationDelay,
    choices: [
      // Only the data of this account can be mixed with the one of the cloud
      if (isOwner)
        (
          label: t.backup.sync.use_cloud,
          value: sync.downloadEverything,
          isDangerous: false,
        )
      else
        (
          label: t.backup.sync.use_cloud,
          value: SessionService.instance.replaceBackupWithCloud,
          isDangerous: true,
        ),
      (
        label: t.backup.sync.keep_backup,
        value: sync.replaceCloudWithLocal,
        isDangerous: true,
      ),
    ],
  );
  if (choice == null || !context.mounted) return;

  // It deletes the restored backup from this device
  if (choice == SessionService.instance.replaceBackupWithCloud &&
      !await confirmDiscardingData(context)) {
    return;
  }
  if (!context.mounted) return;

  // It deletes from the cloud, and from the other devices, what is not here
  if (choice == sync.replaceCloudWithLocal &&
      !await showDangerDialog(
        context,
        title: t.backup.sync.keep_confirm_title,
        message: t.backup.sync.keep_confirm_message,
        confirmText: t.backup.sync.keep_confirm,
        confirmAfter: confirmationDelay,
      )) {
    return;
  }
  if (!context.mounted) return;

  showSyncResult(t, await showProgress(context, choice));
}
