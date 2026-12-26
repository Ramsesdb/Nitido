import 'package:flutter/material.dart';
import 'package:nitido/app/settings/pages/backup/export_page.dart';
import 'package:nitido/core/database/backup/auto_backup_logic.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';

/// Warns in the home that many changes have no backup. It is not shown while
/// the automatic copies are on, and any backup makes it disappear.
///
/// It does not say how many changes there are, as they can be of the accounts
/// of the hidden mode.
class BackupReminderCard extends StatefulWidget {
  const BackupReminderCard({super.key});

  @override
  State<BackupReminderCard> createState() => _BackupReminderCardState();
}

class _BackupReminderCardState extends State<BackupReminderCard> {
  late final Stream<bool> _isNeeded = Rx.combineLatest4(
    TransactionService.instance.countTransactions(),
    AppDataService.instance.getAppDataItem(
      AppDataKey.lastBackupTransactionCount,
    ),
    AppDataService.instance.getAppDataItem(
      AppDataKey.backupReminderSnoozedUntil,
    ),
    UserSettingService.instance.getSettingFromDB(SettingKey.autoBackupEnabled),
    (count, countAtLastBackup, snoozedUntil, autoBackupEnabled) =>
        autoBackupEnabled != '1' &&
        AutoBackupLogic.needsReminder(
          currentCount: count,
          countAtLastBackup: int.tryParse(countAtLastBackup ?? ''),
          snoozedUntil: DateTime.tryParse(snoozedUntil ?? ''),
          now: DateTime.now(),
        ),
  );

  Future<void> _snooze() => AppDataService.instance.setItem(
    AppDataKey.backupReminderSnoozedUntil,
    DateTime.now().add(AutoBackupLogic.reminderSnooze).toIso8601String(),
  );

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _isNeeded,
    builder: (context, snapshot) =>
        snapshot.data == true ? _card(context) : const SizedBox.shrink(),
  );

  Widget _card(BuildContext context) {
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
            Icon(Icons.shield_outlined, color: theme.colorScheme.primary),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    t.descr(x: AutoBackupLogic.reminderThreshold),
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
                        onPressed: () =>
                            RouteUtils.pushRoute(const ExportDataPage()),
                        child: Text(t.action),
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
