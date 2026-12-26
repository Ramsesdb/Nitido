import 'package:flutter/material.dart';
import 'package:nitido/app/settings/pages/backup/auto_backup.page.dart';
import 'package:nitido/app/settings/pages/backup/export_page.dart';
import 'package:nitido/core/database/backup/auto_backup_logic.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';

/// Warns in the home that the user may not have a backup: the automatic copies
/// are failing or lack something, or they are off and many changes have no
/// backup. A good backup makes it disappear.
///
/// It does not say how many changes there are, as they can be of the accounts
/// of the hidden mode.
class BackupReminderCard extends StatefulWidget {
  const BackupReminderCard({super.key});

  @override
  State<BackupReminderCard> createState() => _BackupReminderCardState();
}

/// Why the card is shown: what is wrong with the automatic copies, or null if
/// it is that many changes have no backup
typedef _Reason = ({AutoBackupError? error});

class _BackupReminderCardState extends State<BackupReminderCard> {
  late final Stream<_Reason?> _reason = Rx.combineLatest5(
    TransactionService.instance.countTransactions(),
    AppDataService.instance.getAppDataItem(
      AppDataKey.lastBackupTransactionCount,
    ),
    AppDataService.instance.getAppDataItem(
      AppDataKey.backupReminderSnoozedUntil,
    ),
    AppDataService.instance.getAppDataItem(AppDataKey.autoBackupLastError),
    UserSettingService.instance.getSettingFromDB(SettingKey.autoBackupEnabled),
    (count, countAtLastBackup, snoozedUntil, lastError, autoBackupEnabled) {
      final until = DateTime.tryParse(snoozedUntil ?? '');
      final now = DateTime.now();

      // While they work, the automatic copies are enough
      if (autoBackupEnabled == '1') {
        final error = AutoBackupError.values.asNameMap()[lastError];
        final isSnoozed = until != null && now.isBefore(until);
        return error == null || isSnoozed ? null : (error: error);
      }

      final isNeeded = AutoBackupLogic.needsReminder(
        currentCount: count,
        countAtLastBackup: int.tryParse(countAtLastBackup ?? ''),
        snoozedUntil: until,
        now: now,
      );
      return isNeeded ? (error: null) : null;
    },
  );

  Future<void> _snooze() => AppDataService.instance.setItem(
    AppDataKey.backupReminderSnoozedUntil,
    DateTime.now().add(AutoBackupLogic.reminderSnooze).toIso8601String(),
  );

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _reason,
    builder: (context, snapshot) => switch (snapshot.data) {
      null => const SizedBox.shrink(),
      final reason => _card(context, reason.error),
    },
  );

  Widget _card(BuildContext context, AutoBackupError? error) {
    final t = Translations.of(context).backup.reminder;
    final theme = Theme.of(context);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return Card(
      elevation: 0,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(getCardBorderRadius()),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            error == null
                ? Icon(Icons.shield_outlined, color: theme.colorScheme.primary)
                : Icon(
                    Icons.gpp_maybe_outlined,
                    color: theme.colorScheme.error,
                  ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    error == null ? t.title : t.failing_title,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    error == null
                        ? t.descr(x: AutoBackupLogic.reminderThreshold)
                        : autoBackupErrorText(error),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilledButton.tonal(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          shape: buttonShape,
                        ),
                        onPressed: () => RouteUtils.pushRoute(
                          error == null
                              ? const ExportDataPage()
                              : const AutoBackupPage(),
                        ),
                        child: Text(error == null ? t.action : t.review),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          shape: buttonShape,
                        ),
                        onPressed: _snooze,
                        child: Text(t.later),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
