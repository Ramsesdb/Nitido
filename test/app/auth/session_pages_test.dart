import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nitido/app/auth/returning_user_flow.dart';
import 'package:nitido/app/auth/session_service.dart';
import 'package:nitido/app/auth/welcome_screen.dart';
import 'package:nitido/app/onboarding/onboarding.dart';
import 'package:nitido/app/settings/more_actions.page.dart';
import 'package:nitido/app/settings/pages/backup/backup_settings.page.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/database/utils/app_reset.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import '../../auto_import/support/fake_listener.dart';
import '../../support/app_database.dart';
import '../../support/app_widget.dart';
import '../../support/fake_account.dart';
import '../../support/file_picker.dart';
import '../../support/memory_cloud.dart';

void main() {
  useAppDatabase();

  late MemoryCloud cloud;
  late Device device;
  late FakeAccount account;

  setUpAll(() {
    // The fonts are never downloaded
    fonts.httpClient = MockClient((_) => Completer<http.Response>().future);
  });

  setUp(() async {
    FakeListener();
    FlutterSecureStorage.setMockInitialValues({});
    await db.delete(db.pendingImports).go();
    await UserSettingService.instance.initializeGlobalStateMap();
    await AppDataService.instance.initializeGlobalStateMap();
    await UserSettingService.instance.setItem(
      SettingKey.firebaseSyncEnabled,
      '1',
    );
    for (final key in [AppDataKey.onboarded, AppDataKey.introSeen]) {
      await AppDataService.instance.setItem(key, null);
    }
    // As when the app starts: unlocked unless the Hidden Mode is on
    await HiddenModeService.instance.init();

    cloud = MemoryCloud();
    device = await Device.main(cloud);
    account = FakeAccount(device);
    SessionService.instance = SessionService.forTesting(
      account,
      sync: device.sync,
    );
  });

  tearDown(() => device.sync.stop());

  Future<void> tap(WidgetTester tester, String text) async {
    await waitFor(tester, find.text(text));
    // What it starts has to use the real clock, as the database does
    await tester.runAsync(() => tester.tap(find.text(text).last));
    await settle(tester);
  }

  /// Taps an answer of a question that may delete data, once it can be.
  Future<void> answer(WidgetTester tester, String text) async {
    await waitFor(tester, find.text(text));
    await tester.pump(const Duration(seconds: 1));
    await tap(tester, text);
  }

  final data = AppLocale.es;

  group('deleting my data', () {
    Future<void> open(WidgetTester tester) async {
      await tester.runAsync(() async {
        await addAccount('mine');
        await addTransaction('t', -1, account: 'mine');
        await device.sync.syncNow();
      });
      await pumpPage(tester, const MoreActionsPage());
    }

    testWidgets('only from this phone', (tester) async {
      await open(tester);
      final t = data.buildSync().more.data;

      await tap(tester, t.delete_all);
      await tap(tester, t.delete_all_device);
      await tap(tester, data.buildSync().ui_actions.confirm);
      await waitFor(tester, find.byType(WelcomeScreen));

      expect(device.uid, isNull);
      expect(await tester.runAsync(device.accounts), isEmpty);
      expect(await tester.runAsync(device.transactions), isEmpty);
      expect(cloud.ids('transactions'), {'t'});
      await closePage(tester);
    });

    testWidgets('says that the cloud could not be deleted', (tester) async {
      await open(tester);
      final t = data.buildSync().more.data;
      cloud.isOffline = true;

      await tap(tester, t.delete_all);
      await tap(tester, t.delete_all_cloud);
      await tap(tester, data.buildSync().ui_actions.confirm);
      await waitFor(tester, find.text(t.delete_all_cloud_failed));

      expect(find.byType(MoreActionsPage), findsOneWidget);
      expect(await tester.runAsync(device.accounts), hasLength(1));
      await closePage(tester);
    });

    testWidgets('says that the automatic copies will be off', (tester) async {
      Future<void> set(String? value) => tester.runAsync(
        () => UserSettingService.instance.setItem(
          SettingKey.autoBackupEnabled,
          value,
        ),
      );
      await set('1');
      await open(tester);
      final t = data.buildSync();

      await tap(tester, t.more.data.delete_all);
      expect(
        find.textContaining(t.backup.auto.deletion_notice),
        findsOneWidget,
      );
      await tap(tester, t.ui_actions.cancel);
      await set(null);
      await closePage(tester);
    });

    testWidgets('cancelling keeps everything', (tester) async {
      await open(tester);
      final t = data.buildSync();

      await tap(tester, t.more.data.delete_all);
      await tap(tester, t.more.data.delete_all_device);
      await tap(tester, t.ui_actions.cancel);

      expect(device.uid, 'me');
      expect(await tester.runAsync(device.accounts), hasLength(1));
      await closePage(tester);
    });
  });

  group('signing out', () {
    testWidgets('warns about what is not in the cloud', (tester) async {
      await tester.runAsync(() => addAccount('mine'));
      cloud.isOffline = true;
      await pumpPage(tester, const MoreActionsPage());
      final t = data.buildSync().more.account;

      await tap(tester, t.sign_out);
      await tap(tester, t.sign_out_delete);
      await waitFor(tester, find.textContaining(t.sign_out_unsynced));
      expect(
        find.textContaining(t.sign_out_pending_imports(n: 1)),
        findsNothing,
      );
      await tap(tester, data.buildSync().ui_actions.cancel);

      expect(device.uid, 'me');
      expect(await tester.runAsync(device.accounts), hasLength(1));
      await closePage(tester);
    });

    testWidgets('warns about the movements to review', (tester) async {
      await tester.runAsync(() async {
        await addAccount('mine');
        await db.customStatement(
          'INSERT INTO pendingImports '
          '(id, amount, currencyId, date, type, rawText, channel) VALUES '
          "('p', 10, 'VES', '2026-01-01', 'E', 'message of the bank', 'sms')",
        );
      });
      await pumpPage(tester, const MoreActionsPage());
      final t = data.buildSync().more.account;

      await tap(tester, t.sign_out);
      await tap(tester, t.sign_out_delete);
      await waitFor(
        tester,
        find.textContaining(t.sign_out_pending_imports(n: 1)),
      );
      await tap(tester, data.buildSync().ui_actions.cancel);

      expect(
        await tester.runAsync(() => db.select(db.pendingImports).get()),
        hasLength(1),
      );
      await closePage(tester);
    });

    testWidgets('can keep the data', (tester) async {
      await tester.runAsync(() => addAccount('mine'));
      await pumpPage(tester, const MoreActionsPage());
      final t = data.buildSync().more.account;

      await tap(tester, t.sign_out);
      await tap(tester, t.sign_out_keep);
      await waitFor(tester, find.byType(WelcomeScreen));

      expect(device.uid, isNull);
      expect(await tester.runAsync(device.accounts), hasLength(1));
      await closePage(tester);
    });
  });

  testWidgets('deleting the account keeps the app open', (tester) async {
    await tester.runAsync(() => addAccount('mine'));
    await pumpPage(tester, const MoreActionsPage());
    final t = data.buildSync().more.account;

    await tap(tester, t.delete);
    await tap(tester, t.delete);
    await waitFor(tester, find.text(t.delete_done));

    expect(account.isDeleted, isTrue);
    expect(find.text(t.sign_in), findsOneWidget);
    expect(find.text(t.delete), findsNothing);
    expect(await tester.runAsync(device.accounts), hasLength(1));
    await closePage(tester);
  });

  group('the welcome screen', () {
    setUp(() async {
      await device.sync.forgetLocalData(() async {});
      device.uid = null;
      cloud.put('accounts', 'cloud', {
        'id': 'cloud',
        'name': 'cloud',
        'iniValue': 12000,
        'date': '2020-01-01T00:00:00.000',
        'type': 'normal',
        'iconId': 'wallet',
        'displayOrder': 0,
        'currencyId': 'USD',
      });
    });

    testWidgets('recognizes a returning user', (tester) async {
      await pumpPage(tester, const WelcomeScreen());
      await tap(tester, 'Iniciar con Google');
      await waitFor(tester, find.byType(ReturningUserFlow));
      await closePage(tester);

      // The app is closed there, and opened again
      await tester.runAsync(AppDataService.instance.initializeGlobalStateMap);
      expect(appStateData[AppDataKey.onboarded], '1');
      expect(appStateData[AppDataKey.introSeen], '1');
    });

    testWidgets('does not start from scratch without connection', (
      tester,
    ) async {
      cloud.isOffline = true;
      await pumpPage(tester, const WelcomeScreen());
      await tap(tester, 'Iniciar con Google');
      await waitFor(
        tester,
        find.text(data.buildSync().more.account.sign_in_offline),
      );

      expect(find.byType(OnboardingPage), findsNothing);
      expect(device.uid, isNull);
      expect(appStateData[AppDataKey.onboarded], isNot('1'));

      // The same button tries it again
      cloud.isOffline = false;
      await tap(tester, 'Iniciar con Google');
      await waitFor(tester, find.byType(ReturningUserFlow));
      await closePage(tester);
    });

    for (final isCloudEmpty in [true, false]) {
      testWidgets('what is on this phone is only deleted after a second yes, '
          '${isCloudEmpty ? 'starting clean' : 'using the cloud'}', (
        tester,
      ) async {
        if (isCloudEmpty) device.clouds['me'] = MemoryCloud();
        await tester.runAsync(() => addAccount('mine'));
        await pumpPage(tester, const WelcomeScreen());
        final t = data.buildSync();
        final discard = isCloudEmpty
            ? t.more.account.unowned_discard
            : t.more.account.both_cloud;

        await tap(tester, 'Iniciar con Google');
        await tap(tester, discard);
        await waitFor(tester, find.text(t.more.account.discard_confirm_title));
        await tap(tester, t.ui_actions.cancel);

        expect(device.uid, isNull);
        expect((await tester.runAsync(device.accounts))!.keys, ['mine']);

        await tap(tester, 'Iniciar con Google');
        await tap(tester, discard);
        await tap(tester, t.more.account.discard_confirm);
        await waitFor(
          tester,
          find.byType(isCloudEmpty ? OnboardingPage : ReturningUserFlow),
        );

        expect(
          (await tester.runAsync(device.accounts))!.keys,
          isCloudEmpty ? isEmpty : ['cloud'],
        );
        await closePage(tester);
      });

      testWidgets('a double tap does not skip the second question, '
          '${isCloudEmpty ? 'starting clean' : 'using the cloud'}', (
        tester,
      ) async {
        if (isCloudEmpty) device.clouds['me'] = MemoryCloud();
        await tester.runAsync(() => addAccount('mine'));
        await pumpPage(tester, const WelcomeScreen());
        final t = data.buildSync();
        final discard = isCloudEmpty
            ? t.more.account.unowned_discard
            : t.more.account.both_cloud;

        await tap(tester, 'Iniciar con Google');
        await waitFor(tester, find.text(discard));
        await tester.runAsync(() => tester.tap(find.text(discard)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        // The second tap of a double one. On a phone the button that deletes
        // can appear right under the finger
        final delete = find.widgetWithText(
          FilledButton,
          t.more.account.discard_confirm,
        );
        await tester.runAsync(() => tester.tapAt(tester.getCenter(delete)));
        await settle(tester);

        expect(delete, findsOneWidget);
        expect((await tester.runAsync(device.accounts))!.keys, ['mine']);

        await tap(tester, t.ui_actions.cancel);
        await closePage(tester);
      });
    }

    testWidgets('stays there if no backup is picked', (tester) async {
      selectFile(null);
      await pumpPage(tester, const WelcomeScreen());
      final t = data.buildSync();

      await tap(tester, t.backup.import.restore_backup);
      await tap(tester, t.general.understood);
      await waitFor(tester, find.text(t.backup.no_file_selected));

      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(appStateData[AppDataKey.onboarded], isNot('1'));
      await closePage(tester);
    });

    testWidgets('a pending deletion does not take what the backup brings', (
      tester,
    ) async {
      final platform = FlutterSecureStoragePlatform.instance;
      addTearDown(() => FlutterSecureStoragePlatform.instance = platform);

      late File receipt;
      late File undoCopy;
      await tester.runAsync(() async {
        await addAccount('mine');
        await addTransaction('t', -1, account: 'mine');

        final folder = await Directory.systemTemp.createTemp('receipt_');
        final source = File('${folder.path}/factura.pdf')
          ..writeAsStringSync('factura de prueba');
        final attachment = await AttachmentsService.instance.attach(
          ownerType: AttachmentOwnerType.transaction,
          ownerId: 't',
          sourceFile: source,
        );
        receipt = await AttachmentsService.instance.resolveFile(attachment);
        undoCopy = File(await db.preRestoreBackupPath);
        final backup = await BackupDatabaseService().exportDatabaseFile(
          folder.path,
        );
        selectFile(backup.path);

        // The keys can not be deleted, so the deletion stays pending
        FlutterSecureStoragePlatform.instance = _BrokenStorage({'key': 'v'});
        expect(await resetApp(sync: device.sync), isFalse);
      });
      expect(receipt.existsSync(), isFalse);

      await pumpPage(tester, const WelcomeScreen());
      final t = data.buildSync();

      await tap(tester, t.backup.import.restore_backup);
      await tap(tester, t.general.understood);
      await waitFor(tester, find.text(t.more.data.delete_all_incomplete_title));
      await tester.runAsync(() => tester.tap(find.text(t.general.understood)));
      // Without painting the app, the rest happens in real time
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );

      expect(appStateData[AppDataKey.onboarded], '1');
      expect(await tester.runAsync(device.accounts), hasLength(1));
      expect(receipt.existsSync(), isTrue);
      expect(undoCopy.existsSync(), isTrue);
      await closePage(tester);
    });

    testWidgets('restores a backup in a new phone', (tester) async {
      await tester.runAsync(() async {
        await UserSettingService.instance.setItem(
          SettingKey.hiddenModeEnabled,
          '1',
        );
        await addAccount('from backup');
        final folder = File(await db.databasePath).parent;
        final backup = await BackupDatabaseService().exportDatabaseFile(
          folder.path,
        );
        selectFile(backup.path);
        await resetApp(sync: device.sync);
      });
      await pumpPage(tester, const WelcomeScreen());
      final t = data.buildSync();

      await tap(tester, t.backup.import.restore_backup);
      await tap(tester, t.general.understood);

      // The PIN is not in the backup
      await waitFor(tester, find.text(t.backup.import.hidden_mode_lost));
      expect(await tester.runAsync(device.accounts), hasLength(1));
      expect(appStateSettings[SettingKey.hiddenModeEnabled], '0');

      await tester.runAsync(() => tester.tap(find.text(t.general.understood)));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      expect(appStateData[AppDataKey.onboarded], '1');
      expect(appStateData[AppDataKey.introSeen], '1');
      expect(device.uid, isNull);
      await closePage(tester);
    });
  });

  group('the copy in the cloud', () {
    testWidgets('can not be used without a session', (tester) async {
      device.uid = null;
      await pumpPage(tester, const BackupSettingsPage());
      final t = data.buildSync().backup.sync;

      expect(find.text(t.sign_in_descr), findsOneWidget);
      expect(find.text(t.upload), findsNothing);
      expect(find.text(t.download), findsNothing);
      await closePage(tester);
    });

    testWidgets('says what was really done', (tester) async {
      await tester.runAsync(() => addAccount('mine'));
      await pumpPage(tester, const BackupSettingsPage());
      final t = data.buildSync();

      cloud.isOffline = true;
      await tap(tester, t.backup.sync.upload);
      await tap(tester, t.ui_actions.continue_text);
      await waitFor(tester, find.byType(SnackBar));
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(t.backup.sync.offline),
        ),
        findsOneWidget,
      );
      expect(find.textContaining(t.backup.sync.never), findsOneWidget);

      cloud.isOffline = false;
      await tap(tester, t.backup.sync.upload);
      await tap(tester, t.ui_actions.continue_text);
      await waitFor(tester, find.textContaining('Última sincronización'));
      expect(cloud.ids('accounts'), {'mine'});
      await closePage(tester);
    });

    testWidgets('asks before mixing a backup of another account', (
      tester,
    ) async {
      await tester.runAsync(() => addAccount('mine'));
      final other = device.clouds['other'] = MemoryCloud();
      device.uid = 'other';
      await pumpPage(tester, const BackupSettingsPage());
      final t = data.buildSync();

      await tap(tester, t.backup.sync.upload);
      await waitFor(tester, find.text(t.backup.sync.restored_title));
      expect(
        find.text(t.backup.sync.restored_other_owner(email: '')),
        findsOneWidget,
      );
      expect(other.ids('accounts'), isEmpty);

      // Keeping the backup takes a second yes
      await answer(tester, t.backup.sync.keep_backup);
      await tap(tester, t.ui_actions.cancel);
      expect(other.ids('accounts'), isEmpty);

      await tap(tester, t.backup.sync.upload);
      await answer(tester, t.backup.sync.keep_backup);
      await answer(tester, t.backup.sync.keep_confirm);
      await waitFor(tester, find.byType(SnackBar));
      expect(other.ids('accounts'), {'mine'});
      await closePage(tester);
    });

    testWidgets('says that the cloud deletes again what a backup recovers', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await addAccount('mine');
        await addTransaction('mistake', -1, account: 'mine');
        await addTransaction('lunch', -5, account: 'mine');
        await device.sync.syncNow();
        final backup = '${File(await db.databasePath).parent.path}/before.db';
        await db.customStatement('VACUUM INTO ?', [backup]);
        await db.customStatement("DELETE FROM transactions WHERE id='mistake'");
        await device.sync.syncNow();
        selectFile(backup);
      });
      await pumpPage(tester, const BackupSettingsPage());
      final t = data.buildSync();

      await tap(tester, t.backup.import.restore_backup);
      await tester.runAsync(() => tester.tap(find.text(t.general.understood)));
      await waitFor(tester, find.text(t.backup.sync.restored_title));
      // The second tap of a double one does not choose
      for (final text in [t.backup.sync.use_cloud, t.backup.sync.keep_backup]) {
        await tester.tap(find.text(text));
        await tester.pump();
      }
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(cloud.ids('transactions'), {'lunch'});
      expect(find.textContaining('volverá a borrarse'), findsOneWidget);
      await tap(tester, t.backup.sync.not_now);
      expect(await tester.runAsync(device.transactions), contains('mistake'));
      // Changed after restoring, so it is not in the backup nor uploaded
      await tester.runAsync(
        () => db.customStatement(
          "UPDATE transactions SET value = -7 WHERE id = 'lunch'",
        ),
      );

      // Neither of the two buttons chooses for the user
      for (final button in [t.backup.sync.upload, t.backup.sync.download]) {
        await tap(tester, button);
        await waitFor(tester, find.text(t.backup.sync.restored_title));
        await tap(tester, t.backup.sync.not_now);
      }
      expect(cloud.ids('transactions'), {'lunch'});

      // The same question from the settings
      await tap(tester, t.backup.sync.download);
      await answer(tester, t.backup.sync.use_cloud);
      await waitFor(tester, find.byType(SnackBar));
      expect(await tester.runAsync(device.transactions), {'lunch': -7.0});
      await closePage(tester);
    });

    testWidgets('can replace a backup of nobody knows who', (tester) async {
      await tester.runAsync(() async {
        await addAccount('mine');
        await device.sync.syncNow();
        final backup = '${File(await db.databasePath).parent.path}/old.db';
        await db.customStatement('VACUUM INTO ?', [backup]);
        // What the migration leaves in a database of a previous version
        sqlite3.open(backup)
          ..execute("DELETE FROM appData WHERE appDataKey LIKE 'sync%'")
          ..execute("INSERT INTO appData VALUES ('syncOwner', '?')")
          ..execute("UPDATE accounts SET id = 'old', name = 'old'")
          ..dispose();
        selectFile(backup);
      });
      await pumpPage(tester, const BackupSettingsPage());
      final t = data.buildSync();

      await tap(tester, t.backup.import.restore_backup);
      await tap(tester, t.general.understood);
      await waitFor(tester, find.text(t.backup.sync.restored_title));
      expect(
        find.text(t.backup.sync.restored_unknown_owner(email: '')),
        findsOneWidget,
      );
      expect((await tester.runAsync(device.accounts))!.keys, ['old']);

      // The restored backup is only deleted after a second yes
      await answer(tester, t.backup.sync.use_cloud);
      await tap(tester, t.ui_actions.cancel);
      expect((await tester.runAsync(device.accounts))!.keys, ['old']);

      await tap(tester, t.backup.sync.upload);
      await answer(tester, t.backup.sync.use_cloud);
      await tap(tester, t.more.account.discard_confirm);
      await waitFor(tester, find.byType(SnackBar));
      expect((await tester.runAsync(device.accounts))!.keys, ['mine']);
      expect(cloud.ids('accounts'), {'mine'});
      await closePage(tester);
    });
  });
}

class _BrokenStorage extends TestFlutterSecureStoragePlatform {
  _BrokenStorage(super.data);

  @override
  Future<void> deleteAll({required Map<String, String> options}) =>
      throw PlatformException(code: 'keystore');
}
