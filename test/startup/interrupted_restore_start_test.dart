import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/core/services/notifications/reminders_service.dart';
import 'package:nitido/main.dart';
import 'package:path/path.dart' as path;

import '../auto_import/support/fake_listener.dart';
import 'startup_support.dart';

void main() {
  testWidgets('a restore cut by closing the app can be undone once it starts '
      'again', (tester) async {
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (_) {};
    late Directory docs;
    late bool started;

    await tester.runAsync(() async {
      docs = useTempDocuments();
      FakeListener();
      // The data of the restore, that got in, and the one of before, whole
      await AppDB.instance.customStatement(
        "INSERT INTO appData VALUES ('unfinishedRestore', '0')",
      );
      File(
        path.join(docs.path, 'pre_restore.db.complete'),
      ).writeAsStringSync('mine');

      final escaped = launchApp(tester);
      started = await waitFor(
        () => find
            .byType(NitidoAppEntryPoint, skipOffstage: false)
            .evaluate()
            .isNotEmpty,
      );
      expect(escaped, isEmpty);
      await RemindersService.instance.dispose();
      AutoImportController.instance.dispose();
    });

    await closeApp(tester);
    FlutterError.onError = previousOnError;

    expect(started, isTrue);
    expect(
      File(path.join(docs.path, 'pre_restore.db')).readAsStringSync(),
      'mine',
    );
    expect(
      File(path.join(docs.path, 'pre_restore.db.complete')).existsSync(),
      isFalse,
    );
  });
}
