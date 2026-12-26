import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/home/widgets/backup_reminder_card.dart';
import 'package:nitido/app/settings/pages/backup/auto_backup.page.dart';
import 'package:nitido/app/settings/pages/backup/export_page.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../../support/app_database.dart';
import '../../../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  final settings = UserSettingService.instance;
  final appData = AppDataService.instance;

  Future<void> prepare(int transactions) async {
    await settings.setItem(SettingKey.autoBackupEnabled, null);
    await appData.setItem(AppDataKey.autoBackupLastError, null);
    await appData.setItem(AppDataKey.lastBackupTransactionCount, null);
    await appData.setItem(AppDataKey.backupReminderSnoozedUntil, null);
    await addAccount('a');
    for (var i = 0; i < transactions; i++) {
      await addTransaction('t$i', -1, account: 'a');
    }
  }

  Future<void> show(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrapWithApp(
        const SingleChildScrollView(child: BackupReminderCard()),
        textScale: 1.3,
      ),
    );
    await settle(tester);
  }

  Finder title() => find.text(t.backup.reminder.title);

  testWidgets('warns from 50 changes, until there is a backup', (tester) async {
    await tester.runAsync(() => prepare(49));
    await show(tester);
    expect(title(), findsNothing);

    await tester.runAsync(() => addTransaction('t49', -1, account: 'a'));
    await settle(tester);
    expect(title(), findsOneWidget);
    expect(find.text(t.backup.reminder.descr(x: 50)), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.runAsync(BackupDatabaseService().recordBackupDone);
    await settle(tester);
    expect(title(), findsNothing);

    await unmount(tester);
  });

  testWidgets('can be put off for a week', (tester) async {
    await tester.runAsync(() => prepare(50));
    await show(tester);

    await tester.runAsync(() => tester.tap(find.text(t.backup.reminder.later)));
    await settle(tester);

    expect(title(), findsNothing);
    final until = DateTime.parse(
      appStateData[AppDataKey.backupReminderSnoozedUntil]!,
    );
    expect(
      until.difference(DateTime.now()).inHours,
      inInclusiveRange(167, 168),
    );

    await unmount(tester);
  });

  testWidgets('is not shown while the automatic copies are on', (tester) async {
    await tester.runAsync(() async {
      await prepare(60);
      await settings.setItem(SettingKey.autoBackupEnabled, '1');
    });
    await show(tester);
    expect(title(), findsNothing);

    await tester.runAsync(
      () => settings.setItem(SettingKey.autoBackupEnabled, '0'),
    );
    await settle(tester);
    expect(title(), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('warns while the automatic copies fail, even without changes '
      'to count', (tester) async {
    final service = AutoBackupService.instance;
    addTearDown(service.resetForTesting);
    await tester.runAsync(() async {
      await prepare(1);
      await appData.setItem(AppDataKey.onboarded, '1');
      // The folder was deleted
      await settings.setItem(
        SettingKey.autoBackupFolder,
        '${Directory.systemTemp.path}/nitido_deleted_folder',
      );
      await settings.setItem(SettingKey.autoBackupEnabled, '1');
      await service.runIfDue();
    });
    await show(tester);

    expect(find.text(t.backup.reminder.failing_title), findsOneWidget);
    expect(find.text(t.backup.auto.errors.folder_unavailable), findsOneWidget);
    expect(title(), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(t.backup.reminder.review));
    await settle(tester);
    expect(find.byType(AutoBackupPage), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('about the automatic copies can be put off too', (tester) async {
    await tester.runAsync(() async {
      await prepare(1);
      await settings.setItem(SettingKey.autoBackupEnabled, '1');
      await appData.setItem(
        AppDataKey.autoBackupLastError,
        AutoBackupError.failed.name,
      );
    });
    await show(tester);
    expect(find.text(t.backup.reminder.failing_title), findsOneWidget);

    await tester.runAsync(() => tester.tap(find.text(t.backup.reminder.later)));
    await settle(tester);

    expect(find.text(t.backup.reminder.failing_title), findsNothing);
    await unmount(tester);
  });

  testWidgets('opens the export', (tester) async {
    await tester.runAsync(() => prepare(50));
    await show(tester);

    await tester.tap(find.text(t.backup.reminder.action));
    await settle(tester);

    expect(find.byType(ExportDataPage), findsOneWidget);
    await unmount(tester);
  });
}
