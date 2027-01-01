import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/auth/session_service.dart';
import 'package:nitido/app/settings/pages/backup/backup_settings.page.dart';
import 'package:nitido/app/settings/pages/backup/import_csv.page.dart';
import 'package:nitido/app/settings/widgets/pin_modal.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/app_database.dart';
import '../support/fake_account.dart';
import '../support/file_picker.dart';
import '../support/hidden_mode.dart';
import '../support/memory_cloud.dart';

void main() {
  useAppDatabase();

  final settings = UserSettingService.instance;

  // As when the app starts: unlocked unless the Hidden Mode is on
  setUp(HiddenModeService.instance.init);

  Future<void> pumpFor(WidgetTester tester, int rounds) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Lets the real async work (the files and the database) finish. In a slow
  /// computer a restore takes longer: while the page shows that it is working,
  /// and does not ask anything, going on would close the database halfway.
  Future<void> settle(WidgetTester tester) async {
    await pumpFor(tester, 40);

    bool isWorking() =>
        find.byType(CircularProgressIndicator).evaluate().isNotEmpty &&
        find.text(t.ui_actions.cancel).evaluate().isEmpty;
    if (!isWorking()) return;

    for (var i = 0; i < 2000 && isWorking(); i++) {
      await pumpFor(tester, 1);
    }
    await pumpFor(tester, 20);
  }

  /// Opens [page] over an empty one, as it closes when it finishes.
  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    await LocaleSettings.setLocale(AppLocale.en);

    await tester.pumpWidget(
      TranslationProvider(
        child: Builder(
          builder: (context) => MaterialApp(
            navigatorKey: navigatorKey,
            scaffoldMessengerKey: snackbarKey,
            theme: getThemeData(
              context,
              isDark: false,
              amoledMode: false,
              lightDynamic: null,
              darkDynamic: null,
              accentColor: 'auto',
            ),
            home: const Scaffold(body: Text('home')),
          ),
        ),
      ),
    );
    unawaited(
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => page),
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  Future<void> closeSnackbar(WidgetTester tester) async {
    snackbarKey.currentState?.clearSnackBars();
    await tester.pumpAndSettle();
  }

  testWidgets('the cleanup asks before deleting the receipts', (tester) async {
    late File receipt;
    await tester.runAsync(() async {
      final folder = File(await db.databasePath).parent;
      final service = AttachmentsService.instance;
      receipt = await service.resolveFile(
        await service.attach(
          ownerType: AttachmentOwnerType.transaction,
          ownerId: 'x',
          sourceFile: File('${folder.path}/x.txt')
            ..writeAsStringSync('a receipt'),
        ),
      );
      // As after restoring an older backup
      await db.delete(db.attachments).go();
    });

    await open(tester, const BackupSettingsPage());
    await tap(tester, 'Limpieza de adjuntos huerfanos');
    await tap(tester, 'Cancel');
    expect(receipt.existsSync(), isTrue);

    await tap(tester, 'Limpieza de adjuntos huerfanos');
    await tap(tester, t.ui_actions.delete);
    expect(receipt.existsSync(), isFalse);
    expect(find.textContaining('Limpieza completada: 1'), findsOneWidget);
    await closeSnackbar(tester);
  });

  testWidgets('repairing the data creates a deleted category', (tester) async {
    Future<int> count() async =>
        (await tester.runAsync(() => db.select(db.categories).get()))!.length;

    final before = await count();
    await tester.runAsync(
      () => db.customStatement("DELETE FROM categories WHERE id = 'C16'"),
    );

    await open(tester, const BackupSettingsPage());
    await tap(tester, 'Reparar Datos');
    await tap(tester, 'Reparar');

    expect(await count(), before);
    expect(find.text(t.backup.repair.restored(x: 1)), findsOneWidget);
    await closeSnackbar(tester);
  });

  testWidgets('restores a backup and then undoes it', (tester) async {
    await tester.runAsync(() async {
      await settings.setItem(SettingKey.accentColor, 'backup');
      final folder = File(await db.databasePath).parent;
      final backup = await BackupDatabaseService().exportDatabaseFile(
        folder.path,
      );
      await settings.setItem(SettingKey.accentColor, 'before');
      selectFile(backup.path);
    });

    await open(tester, const BackupSettingsPage());
    expect(find.text(t.backup.import.undo_restore), findsNothing);

    await tap(tester, t.backup.import.restore_backup);
    await tap(tester, 'Cancel');
    expect(appStateSettings[SettingKey.accentColor], 'before');

    await tap(tester, t.backup.import.restore_backup);
    await tap(tester, t.general.understood);
    expect(appStateSettings[SettingKey.accentColor], 'backup');
    expect(find.text(t.backup.import.success), findsOneWidget);
    expect(find.byType(BackupSettingsPage), findsNothing);
    await closeSnackbar(tester);

    await open(tester, const BackupSettingsPage());
    await tap(tester, t.backup.import.undo_restore);
    await tap(tester, t.general.understood);
    expect(appStateSettings[SettingKey.accentColor], 'before');
    await closeSnackbar(tester);
  });

  testWidgets('with the Hidden Mode locked, restoring and undoing ask for the '
      'PIN', (tester) async {
    await tester.runAsync(() async {
      await settings.setItem(SettingKey.accentColor, 'backup');
      final folder = File(await db.databasePath).parent;
      final backup = await BackupDatabaseService().exportDatabaseFile(
        folder.path,
      );
      await settings.setItem(SettingKey.accentColor, 'before');
      selectFile(backup.path);
      // Turned on after the backup
      await enableHiddenMode();
    });
    addTearDown(
      () => tester.runAsync(
        () => HiddenModeService.instance.disableHiddenMode('123456'),
      ),
    );

    Future<void> cancelPin() async {
      expect(find.byType(PinModal), findsOneWidget);
      Navigator.of(tester.element(find.byType(PinModal))).pop(false);
      await settle(tester);
    }

    await open(tester, const BackupSettingsPage());
    await tap(tester, t.backup.import.restore_backup);
    await tap(tester, t.general.understood);
    await cancelPin();
    expect(appStateSettings[SettingKey.accentColor], 'before');

    await tap(tester, t.backup.import.restore_backup);
    await tap(tester, t.general.understood);
    for (final digit in '123456'.split('')) {
      await tester.tap(
        find.descendant(of: find.byType(PinModal), matching: find.text(digit)),
      );
      await tester.pump();
    }
    await settle(tester);
    expect(appStateSettings[SettingKey.accentColor], 'backup');
    // Still on, and locked again
    expect(HiddenModeService.instance.isLocked, isTrue);
    await closeSnackbar(tester);

    await open(tester, const BackupSettingsPage());
    await tap(tester, t.backup.import.undo_restore);
    await tap(tester, t.general.understood);
    await cancelPin();
    expect(appStateSettings[SettingKey.accentColor], 'backup');
  });

  testWidgets('a restore says that the automatic copies are off', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final folder = File(await db.databasePath).parent;
      final backup = await BackupDatabaseService().exportDatabaseFile(
        folder.path,
      );
      await settings.setItem(SettingKey.autoBackupFolder, folder.path);
      await settings.setItem(SettingKey.autoBackupEnabled, '1');
      selectFile(backup.path);
    });

    await open(tester, const BackupSettingsPage());
    expect(find.text(t.backup.auto.enabled), findsOneWidget);

    await tap(tester, t.backup.import.restore_backup);
    await tap(tester, t.general.understood);
    expect(find.text(t.backup.auto.off_after_restore), findsOneWidget);

    await tap(tester, t.general.understood);
    expect(appStateSettings[SettingKey.autoBackupEnabled], '0');
    await closeSnackbar(tester);
  });

  testWidgets('warns before restoring a file that may lack the last changes', (
    tester,
  ) async {
    Future<Set<String>> accounts() async => {
      for (final account in (await tester.runAsync(
        () => db.select(db.accounts).get(),
      ))!)
        account.id,
    };
    await tester.runAsync(() async {
      await addAccount('mine');
      // As the previous versions exported it
      await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
      final file = await db.databasePath;
      final old = await File(file).copy('$file.old.db');
      await addAccount('added later');
      selectFile(old.path);
    });

    await open(tester, const BackupSettingsPage());
    await tap(tester, t.backup.import.restore_backup);
    await tap(tester, t.general.understood);
    expect(find.text(t.backup.import.incomplete_message), findsOneWidget);
    await tap(tester, 'Cancel');

    expect(await accounts(), {'mine', 'added later'});
    expect(find.text(t.backup.no_file_selected), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(BackupSettingsPage), findsOneWidget);

    await tap(tester, t.backup.import.restore_backup);
    await tap(tester, t.general.understood);
    await tap(tester, t.ui_actions.continue_text);
    expect(await accounts(), {'mine'});
    await closeSnackbar(tester);
  });

  testWidgets('a wrong file is explained to the user', (tester) async {
    await tester.runAsync(() async {
      final folder = File(await db.databasePath).parent;
      final file = File('${folder.path}/x.txt')..writeAsStringSync('hello');
      selectFile(file.path);
    });

    await open(tester, const BackupSettingsPage());
    await tap(tester, t.backup.import.restore_backup);
    await tap(tester, t.general.understood);

    expect(find.text(t.backup.import.invalid_file), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await closeSnackbar(tester);
  });

  testWidgets('shows the copy that a failed restore left, to undo it', (
    tester,
  ) async {
    Future<File> previous() async => File(await db.preRestoreBackupPath);
    await tester.runAsync(() async {
      final file = await previous();
      if (await file.exists()) await file.delete();
    });
    await open(tester, const BackupSettingsPage());
    expect(find.text(t.backup.import.undo_restore), findsNothing);

    // As a restore that could not go back, that keeps a copy
    await tester.runAsync(() async {
      await (await previous()).writeAsString('copy');
      selectFile(null);
    });
    await tap(tester, t.backup.import.restore_backup);
    await tap(tester, t.general.understood);

    expect(find.text(t.backup.import.undo_restore), findsOneWidget);
    await closeSnackbar(tester);
  });

  testWidgets('offers apart the data of before a restore that failed', (
    tester,
  ) async {
    await tester.runAsync(() async {
      Future<void> copyTo(String path, String color) async {
        await settings.setItem(SettingKey.accentColor, color);
        final file = File(path);
        if (await file.exists()) await file.delete();
        await db.customStatement('VACUUM INTO ?', [path]);
      }

      // A restore that could not go back, and then one that worked
      await copyTo(await db.keptRestoreCopyPath, 'failed');
      await copyTo(await db.preRestoreBackupPath, 'previous');
      await settings.setItem(SettingKey.accentColor, 'now');
    });

    await open(tester, const BackupSettingsPage());
    expect(find.text(t.backup.import.undo_restore), findsOneWidget);

    await tap(tester, t.backup.import.recover_failed_restore);
    await tap(tester, t.general.understood);
    expect(appStateSettings[SettingKey.accentColor], 'failed');
    await closeSnackbar(tester);

    // Once it is back, only the last restore is left to undo
    await open(tester, const BackupSettingsPage());
    expect(find.text(t.backup.import.recover_failed_restore), findsNothing);
    await tap(tester, t.backup.import.undo_restore);
    await tap(tester, t.general.understood);
    expect(appStateSettings[SettingKey.accentColor], 'now');
    await closeSnackbar(tester);
  });

  testWidgets('undoing a restore says that the synchronization is on again', (
    tester,
  ) async {
    final previousSession = SessionService.instance;
    addTearDown(() => SessionService.instance = previousSession);
    await tester.runAsync(() async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({});
      final device = await Device.main(MemoryCloud());
      SessionService.instance = SessionService.forTesting(
        FakeAccount(device),
        sync: device.sync,
      );
      await settings.setItem(SettingKey.firebaseSyncEnabled, '0');
      final folder = File(await db.databasePath).parent;
      final backup = File('${folder.path}/sync_off.db');
      if (await backup.exists()) await backup.delete();
      await db.customStatement('VACUUM INTO ?', [backup.path]);
      await settings.setItem(SettingKey.firebaseSyncEnabled, '1');
      selectFile(backup.path);
      await BackupDatabaseService(sync: device.sync).importDatabase();
    });

    await open(tester, const BackupSettingsPage());
    await tap(tester, t.backup.import.undo_restore);
    await tap(tester, t.general.understood);

    expect(find.text(t.backup.import.sync_on_again), findsOneWidget);
    await tap(tester, t.general.understood);
    await tester.runAsync(
      () => settings.setItem(SettingKey.firebaseSyncEnabled, null),
    );
  });

  Future<dynamic> openCsv(WidgetTester tester, String csv) async {
    await tester.runAsync(() async {
      final folder = File(await db.databasePath).parent;
      final file = File('${folder.path}/x.csv')..writeAsStringSync(csv);
      selectFile(file.path);
    });

    await open(tester, const ImportCSVPage());
    await tap(tester, t.backup.import.tap_to_select_file);

    // The class is private, but not its members
    return tester.state(find.byType(ImportCSVPage));
  }

  /// Goes through all the steps with the columns that the page proposes.
  Future<void> importCsv(WidgetTester tester, dynamic state) async {
    final category = await tester.runAsync(
      () => (db.select(
        db.categories,
      )..where((row) => row.id.equals('category'))).getSingle(),
    );
    state.defaultCategory = Category.fromDB(category!, null);

    for (var i = 0; i < 5; i++) {
      await tester.tap(
        find
            .widgetWithText(FilledButton, t.ui_actions.continue_text)
            .hitTestable(),
      );
      await settle(tester);
    }
    await tester.tap(
      find.widgetWithText(FilledButton, t.backup.import.title).hitTestable(),
    );
    await settle(tester);
  }

  testWidgets('imports a CSV from the page', (tester) async {
    final dynamic state = await openCsv(
      tester,
      'Fecha;Cuenta;Moneda;Monto;Nota;Nota\n'
      '15/03/2026;Banesco;VES;-3.650,00;x;y\n',
    );

    await importCsv(tester, state);

    expect(find.text('home'), findsOneWidget);
    expect(
      find.text(t.backup.import.manual_import.success(x: 1)),
      findsOneWidget,
    );

    await tester.runAsync(() async {
      final account = (await db.select(db.accounts).get()).single;
      final transaction = (await db.select(db.transactions).get()).single;
      expect(account.currencyId, 'VES');
      expect(transaction.value, -3650);
      expect(transaction.date, DateTime(2026, 3, 15));
    });
    await closeSnackbar(tester);
  });

  testWidgets('asks before skipping the movements that look repeated', (
    tester,
  ) async {
    final texts = t.backup.import.manual_import;
    Future<int> count() async =>
        (await tester.runAsync(() => db.select(db.transactions).get()))!.length;

    await tester.runAsync(() async {
      await addAccount('Banco');
      await addTransaction(
        't',
        -2,
        account: 'Banco',
        date: DateTime(2026, 1, 5),
      );
    });
    final dynamic state = await openCsv(
      tester,
      'Fecha,Cuenta,Monto\n2026-01-05,Banco,-2\n',
    );

    await importCsv(tester, state);
    expect(find.text(texts.possible_duplicates.descr(x: 1)), findsOneWidget);
    await tap(tester, 'Cancel');
    expect(await count(), 1);
    expect(find.byType(ImportCSVPage), findsOneWidget);

    await tester.tap(
      find.widgetWithText(FilledButton, t.backup.import.title).hitTestable(),
    );
    await settle(tester);
    await tap(tester, texts.possible_duplicates.import_all);
    expect(await count(), 2);
    expect(find.text(texts.success(x: 1)), findsOneWidget);
    await closeSnackbar(tester);
  });

  testWidgets('a file with more columns than its header is explained', (
    tester,
  ) async {
    final dynamic state = await openCsv(
      tester,
      'Fecha,Monto,Nota\n2026-01-05,-1,234.56,Alquiler\n',
    );

    expect(state.csvData, isNull);
    expect(
      find.text(t.backup.import.manual_import.errors.columns(row: 2)),
      findsOneWidget,
    );
    await closeSnackbar(tester);
  });

  testWidgets('asks for the decimal separator when it is not clear', (
    tester,
  ) async {
    final dynamic state = await openCsv(
      tester,
      'Cuenta;Monto\nBanesco;1.234\nBanesco;3.650\n',
    );
    await tester.tap(
      find
          .widgetWithText(FilledButton, t.ui_actions.continue_text)
          .hitTestable(),
    );
    await settle(tester);

    FilledButton button() => tester.widget(
      find
          .widgetWithText(FilledButton, t.ui_actions.continue_text)
          .hitTestable(),
    );

    expect(state.decimalSeparator, isNull);
    expect(
      find.text(
        t.backup.import.manual_import.decimal_separator_ask(x: '1.234'),
      ),
      findsOneWidget,
    );
    expect(button().onPressed, isNull);

    await tap(tester, t.backup.import.manual_import.decimal_separator);
    await tap(tester, t.backup.import.manual_import.decimal_separator_comma);
    expect(state.decimalSeparator, ',');
    expect(button().onPressed, isNotNull);
  });
}
