import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/auth/startup_error_screen.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/database_rescue.dart';
import 'package:nitido/main.dart';
import 'package:path/path.dart' as path;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'startup_support.dart';

void main() {
  testWidgets('if the database can not be migrated, the user can export it and '
      'try again', (tester) async {
    // Decorations of the desktop that do not work in a test
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (_) {};

    late Directory docs;
    late String databasePath;
    late List<Object> escaped;
    late bool failed;
    late List<File> rescued;
    late bool started;

    await tester.runAsync(() async {
      docs = useTempDocuments();
      databasePath = path.join(docs.path, 'database.db');

      // The query of the version returns nothing, as with a seed interrupted
      final db = sqlite.sqlite3.open(databasePath);
      db.execute('PRAGMA user_version = ${AppDB.instance.schemaVersion}');
      db.execute(
        'CREATE TABLE appData (appDataKey TEXT PRIMARY KEY, appDataValue TEXT)',
      );
      db.execute('CREATE TABLE precious (value TEXT)');
      db.execute("INSERT INTO precious VALUES ('kept')");
      db.dispose();

      escaped = launchApp(tester);
      failed = await waitFor(
        () =>
            splashReleased &&
            find.byType(StartupErrorScreen).evaluate().isNotEmpty,
      );
      rescued = await rescueDatabase();
    });

    expect(failed, isTrue, reason: 'stuck in the splash: $escaped');
    expect(rescued, hasLength(1));
    final copy = sqlite.sqlite3.open(rescued.single.path);
    expect(copy.select('SELECT value FROM precious').single['value'], 'kept');
    copy.dispose();

    // Whatever was wrong is solved
    await tester.runAsync(() async {
      for (final file in docs.listSync().whereType<File>()) {
        if (path.basename(file.path).startsWith('database.db')) {
          file.deleteSync();
        }
      }
      final retry = tester.widget<ButtonStyleButton>(
        find.ancestor(
          of: find.byIcon(Icons.refresh_rounded),
          matching: find.bySubtype<FilledButton>(),
        ),
      );
      runZonedGuarded(retry.onPressed!, (e, _) => escaped.add(e));
      started = await waitFor(
        () => find
            .byType(NitidoAppEntryPoint, skipOffstage: false)
            .evaluate()
            .isNotEmpty,
      );
    });
    await closeApp(tester);
    FlutterError.onError = previousOnError;

    expect(started, isTrue, reason: 'it did not start again: $escaped');
  });

  testWidgets('a file that SQLite can not read is exported as it is', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final docs = useTempDocuments();
      final content = 'not a database ' * 500;
      File(path.join(docs.path, 'database.db')).writeAsStringSync(content);
      File(path.join(docs.path, 'pre_migration.db')).writeAsStringSync('old');
      // The data of before a restore, and of one that was cut in the middle
      File(path.join(docs.path, 'pre_restore.db')).writeAsStringSync('mine');
      File(
        path.join(docs.path, 'pre_restore.db.tmp'),
      ).writeAsStringSync('latest');
      // And of one that could not go back
      File(
        path.join(docs.path, 'pre_restore.db.kept'),
      ).writeAsStringSync('kept');

      final files = await rescueDatabase();

      expect(files.map((file) => file.readAsStringSync()), [
        content,
        'old',
        'mine',
        'latest',
        'kept',
      ]);
      expect(
        files.map((file) => path.basename(file.path)).toSet(),
        hasLength(5),
      );
    });
  });
}
