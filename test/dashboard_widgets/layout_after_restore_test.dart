import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_layout.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeFilePicker extends FilePicker {
  _FakeFilePicker(this.path);
  final String path;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    bool? allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      FilePickerResult([PlatformFile(name: 'backup', size: 0, path: path)]);
}

WidgetDescriptor _w(String id, WidgetType type) => WidgetDescriptor(
  instanceId: id,
  type: type,
  size: WidgetSize.fullWidth,
  config: const {},
);

/// After restoring a backup, the next edit must not overwrite its layout with
/// the previous one.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;
  final db = AppDB.instance;
  final layouts = DashboardLayoutService.instance;

  setUpAll(() async {
    tempRoot = await Directory.systemTemp.createTemp('nitido_layout_test_');
    // The restore asks the synchronization whether the backup is an older one
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tempRoot.path,
        );
  });

  tearDownAll(() async {
    await db.close();
    await tempRoot.delete(recursive: true);
  });

  test('an edit does not overwrite the restored layout', () async {
    await UserSettingService.instance.initializeGlobalStateMap();
    await layouts.load();

    layouts.save(
      DashboardLayout(
        schemaVersion: DashboardLayout.currentSchemaVersion,
        widgets: [_w('restored', WidgetType.recentTransactions)],
      ),
    );
    await layouts.flush();
    await db.customSelect('PRAGMA wal_checkpoint(TRUNCATE)').get();
    final backup = await File(
      await db.databasePath,
    ).copy('${tempRoot.path}/backup.db');

    layouts.save(
      DashboardLayout(
        schemaVersion: DashboardLayout.currentSchemaVersion,
        widgets: [_w('old', WidgetType.quickUse)],
      ),
    );
    await layouts.flush();

    FilePicker.platform = _FakeFilePicker(backup.path);
    expect(await BackupDatabaseService().importDatabase(), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    // The user adds a widget after restoring
    layouts.add(_w('new', WidgetType.accountCarousel));
    await layouts.flush();

    await UserSettingService.instance.initializeGlobalStateMap();
    final stored =
        jsonDecode(appStateSettings[SettingKey.dashboardLayout]!) as Map;
    final ids = (stored['widgets'] as List)
        .map((e) => (e as Map)['instanceId'])
        .toList();
    expect(ids, ['restored', 'new']);
  });

  test('the layout that comes from the cloud is shown', () async {
    await UserSettingService.instance.setItem(
      SettingKey.dashboardLayout,
      jsonEncode(
        DashboardLayout(
          schemaVersion: DashboardLayout.currentSchemaVersion,
          widgets: [_w('cloud', WidgetType.quickUse)],
        ).toJson(),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(layouts.current.widgets.single.instanceId, 'cloud');
  });
}
