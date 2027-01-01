import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/settings/pages/backup/auto_backup.page.dart';
import 'package:nitido/app/settings/pages/backup/export_page.dart';
import 'package:nitido/app/settings/widgets/pin_modal.dart';
import 'package:nitido/core/database/backup/auto_backup_logic.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:path/path.dart' as path;
// ignore: depend_on_referenced_packages
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

import '../support/app_database.dart';
import '../support/fake_backup_saf.dart';
import '../support/hidden_mode.dart';
import '../support/widgets.dart';

/// A folder picker where the user picks [folder], or cancels if it is `null`
class _FolderPicker extends FilePicker {
  _FolderPicker(this.folder);

  final String? folder;

  @override
  Future<String?> getDirectoryPath({
    String? dialogTitle,
    bool lockParentWindow = false,
    String? initialDirectory,
  }) async => folder;
}

/// The share sheet of the phone, that the user closes
class _ShareSheet extends SharePlatform {
  final shared = <String>[];

  @override
  Future<ShareResult> share(ShareParams params) async {
    shared.add(params.files!.single.path);
    return const ShareResult('', ShareResultStatus.dismissed);
  }
}

void main() {
  useAppDatabaseInWidgets();

  final service = AutoBackupService.instance;
  final settings = UserSettingService.instance;
  final appData = AppDataService.instance;

  late Directory folder;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('nitido_page_');
    service.resetForTesting();
    FilePicker.platform = _FolderPicker(folder.path);
    for (final key in [
      SettingKey.autoBackupEnabled,
      SettingKey.autoBackupFolder,
    ]) {
      await settings.setItem(key, null);
    }
    for (final key in [
      AppDataKey.autoBackupLastDate,
      AppDataKey.autoBackupLastError,
      AppDataKey.lastBackupTransactionCount,
    ]) {
      await appData.setItem(key, null);
    }

    await addAccount('a');
    await addTransaction('t', -1, account: 'a');
  });

  tearDown(() => folder.delete(recursive: true));

  List<String> copies() => [
    for (final file in folder.listSync()) path.basename(file.path),
  ];

  /// In a small phone, to notice what does not fit
  Future<void> show(
    WidgetTester tester,
    Widget page, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrapWithApp(page, textScale: textScale));
    await settle(tester);
  }

  /// Lets the copy, that uses real files, finish
  Future<void> settleUntil(WidgetTester tester, bool Function() isDone) async {
    for (var i = 0; i < 100 && !isDone(); i++) {
      await settle(tester, 1);
    }
    await settle(tester, 4);
  }

  Future<void> close(WidgetTester tester) async {
    snackbarKey.currentState?.clearSnackBars();
    await unmount(tester);
    await tester.pump(const Duration(seconds: 10));
  }

  testWidgets('turning them on picks a folder and saves a copy at once', (
    tester,
  ) async {
    await show(tester, const AutoBackupPage());
    expect(find.text(t.backup.auto.folder), findsNothing);

    await tester.tap(find.byType(Switch));
    await settleUntil(
      tester,
      () => find.text(t.backup.auto.done).evaluate().isNotEmpty,
    );

    expect(service.isEnabled, isTrue);
    expect(copies().single, matches(AutoBackupLogic.fileNamePattern));
    expect(find.text(t.backup.auto.done), findsOneWidget);
    expect(find.text(folder.path), findsOneWidget);
    expect(find.text(t.backup.auto.back_up_now), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('stays off if no folder is picked', (tester) async {
    FilePicker.platform = _FolderPicker(null);
    await show(tester, const AutoBackupPage());

    await tester.tap(find.byType(Switch));
    await settle(tester);

    expect(service.isEnabled, isFalse);
    expect(copies(), isEmpty);
    expect(find.text(t.backup.no_directory_selected), findsOneWidget);
    await close(tester);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    await tester.runAsync(() async {
      await settings.setItem(SettingKey.autoBackupEnabled, '1');
      await settings.setItem(
        SettingKey.autoBackupFolder,
        '${folder.path}/copias de seguridad de las finanzas de la casa',
      );
      await appData.setItem(
        AppDataKey.autoBackupLastError,
        AutoBackupError.folderUnavailable.name,
      );
    });

    await show(tester, const AutoBackupPage(), textScale: 1.3);
    expect(find.text(t.backup.auto.errors.folder_unavailable), findsOneWidget);

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -2000),
    );
    await settle(tester);
    expect(find.text(t.backup.auto.never), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('saving the export counts as a backup', (tester) async {
    await show(tester, const ExportDataPage());

    await tester.tap(find.byIcon(Icons.download_rounded));
    await settleUntil(
      tester,
      () => find
          .text(t.backup.export.success(x: folder.path))
          .evaluate()
          .isNotEmpty,
    );

    expect(appStateData[AppDataKey.lastBackupTransactionCount], '1');
    expect(copies().single, endsWith('.zip'));
    expect(find.text(t.backup.export.success(x: folder.path)), findsOneWidget);
    await close(tester);
  });

  testWidgets('shares the export if Android can not save it in the folder', (
    tester,
  ) async {
    final saf = FakeBackupSaf()..install();
    saf.failsToWrite = true;
    FilePicker.platform = _FolderPicker(FakeBackupSaf.folderUri);
    final sheet = _ShareSheet();
    SharePlatform.instance = sheet;
    await show(tester, const ExportDataPage());

    await tester.tap(find.byIcon(Icons.download_rounded));
    await settleUntil(
      tester,
      () => find.text(t.backup.export.save_failed).evaluate().isNotEmpty,
    );

    expect(sheet.shared.single, endsWith('.zip'));
    expect(find.text(t.backup.export.save_failed), findsOneWidget);
    expect(find.textContaining('PlatformException'), findsNothing);
    expect(saf.files, isEmpty);
    expect(appStateData[AppDataKey.lastBackupTransactionCount], isNull);
    await close(tester);
  });

  testWidgets('turning them on asks for the PIN of the hidden mode', (
    tester,
  ) async {
    await tester.runAsync(enableHiddenMode);
    addTearDown(
      () => tester.runAsync(
        () => HiddenModeService.instance.disableHiddenMode('123456'),
      ),
    );
    await show(tester, const AutoBackupPage());

    await tester.tap(find.byType(Switch));
    await settle(tester);

    expect(find.byType(PinModal), findsOneWidget);
    expect(service.isEnabled, isFalse);
    expect(copies(), isEmpty);
    await close(tester);
  });

  testWidgets('copying now and changing the folder ask for the PIN too', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await enableHiddenMode();
      await settings.setItem(SettingKey.autoBackupFolder, folder.path);
      await settings.setItem(SettingKey.autoBackupEnabled, '1');
    });
    addTearDown(
      () => tester.runAsync(
        () => HiddenModeService.instance.disableHiddenMode('123456'),
      ),
    );
    FilePicker.platform = _FolderPicker('${folder.path}/other');
    await show(tester, const AutoBackupPage());

    for (final button in [t.backup.auto.back_up_now, t.backup.auto.folder]) {
      await tester.tap(find.text(button));
      await settle(tester);

      expect(find.byType(PinModal), findsOneWidget);
      // Canceled
      Navigator.of(tester.element(find.byType(PinModal))).pop(false);
      await settle(tester);

      expect(copies(), isEmpty);
      expect(service.folder, folder.path);
    }
    await close(tester);
  });
}
