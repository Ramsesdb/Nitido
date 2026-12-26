import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('nitido_seed_');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => dir.path,
    );
    messenger.setMockMessageHandler('flutter/assets', (message) async {
      final key = Uri.decodeFull(utf8.decode(message!.buffer.asUint8List()));
      if (key.contains('initial_currencies')) return null;
      return ByteData.sublistView(await File(key).readAsBytes());
    });
  });
  tearDownAll(() => dir.delete(recursive: true));

  test('an interrupted first run leaves nothing half saved', () async {
    await expectLater(
      AppDB.instance.select(AppDB.instance.currencies).get(),
      throwsA(anything),
    );

    final raw = sqlite.sqlite3.open('${dir.path}/database.db');
    addTearDown(raw.dispose);
    expect(raw.select('PRAGMA user_version').single.values.first, 0);
    for (final table in ['userSettings', 'appData', 'categories']) {
      expect(
        raw.select('SELECT COUNT(*) FROM $table').single.values.first,
        0,
        reason: '$table: the next start would insert these rows again',
      );
    }
  });
}
