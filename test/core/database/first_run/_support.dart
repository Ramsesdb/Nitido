import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

/// Leaves in the device a database that Drift takes for a new one, with its
/// tables and the rows of [statements], before the app opens it.
void useUnfinishedDatabase(List<String> statements) {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;

  setUpAll(() async {
    folder = await Directory.systemTemp.createTemp('nitido_first_run_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => folder.path,
        );

    final file = File('${folder.path}/database.db');
    final tables = AppDB.forTesting(NativeDatabase(file));
    await tables.customSelect('SELECT 1').get();
    await tables.close();

    final raw = sqlite.sqlite3.open(file.path);
    for (final statement in [...statements, 'PRAGMA user_version = 0']) {
      raw.execute(statement);
    }
    raw.dispose();
  });

  tearDownAll(() async {
    await AppDB.instance.close();
    await folder.delete(recursive: true);
  });
}
