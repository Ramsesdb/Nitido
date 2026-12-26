import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/home/widgets/backup_reminder_card.dart';
import 'package:nitido/app/settings/pages/backup/export_page.dart';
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

    await tester.runAsync(
      () => addTransaction('t49', -1, account: 'a'),
    );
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

    await tester.runAsync(
      () => tester.tap(find.text(t.backup.reminder.later)),
    );
    await settle(tester);

    expect(title(), findsNothing);
    final until = DateTime.parse(
      appStateData[AppDataKey.backupReminderSnoozedUntil]!,
    );
    expect(until.difference(DateTime.now()).inHours, inInclusiveRange(167, 168));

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

  testWidgets('opens the export', (tester) async {
    await tester.runAsync(() => prepare(50));
    await show(tester);

    await tester.tap(find.text(t.backup.reminder.action));
    await settle(tester);

    expect(find.byType(ExportDataPage), findsOneWidget);
    await unmount(tester);
  });
}
