import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';

/// The app is closed just after the data was replaced: nothing else of the
/// restore runs.
class _ClosedWhileRestoring extends BackupDatabaseService {
  final reached = Completer<void>();

  @override
  Future<void> replaceDatabase(String dbPath, String newPath) async {
    await super.replaceDatabase(dbPath, newPath);
    if (dbPath != await db.databasePath) return;

    reached.complete();
    await Completer<void>().future;
  }
}

List<Object?> _read(String file, String sql) {
  final database = sqlite3.open(file);
  final values = [for (final row in database.select(sql)) row.values.single];
  database.dispose();
  return values;
}

List<Object?> _accounts(String file) =>
    _read(file, 'SELECT name FROM accounts');

void main() {
  useAppDatabase();

  // The restore never ends, so this is the only test of the file
  test('the data of before a restore cut in the middle can be undone at the '
      'next start, and the phone keeps its settings', () async {
    final settings = UserSettingService.instance;
    final folder = (await getApplicationDocumentsDirectory()).path;
    final old = '$folder/old.db';
    await addAccount('old');
    await settings.setItem(SettingKey.genericLlmParserEnabled, '1');
    await db.customStatement('VACUUM INTO ?', [old]);
    await settings.setItem(SettingKey.genericLlmParserEnabled, '0');
    await db.customStatement('DELETE FROM accounts');
    await addAccount('today');
    // Of an earlier restore
    await File(await db.preRestoreBackupPath).writeAsString('earlier');

    final service = _ClosedWhileRestoring();
    selectFile(old);
    unawaited(service.importDatabase());
    await service.reached.future;

    // The next start of the app
    await BackupDatabaseService.recoverInterruptedRestore();

    final previous = await BackupDatabaseService().getPreviousDatabase();
    expect(_accounts(previous!.path), ['today']);
    expect(File(await db.completeRestoreCopyPath).existsSync(), isFalse);
    expect(_accounts(await db.databasePath), ['old']);
    expect(
      _read(
        await db.databasePath,
        'SELECT settingValue FROM userSettings '
        "WHERE settingKey = 'genericLlmParserEnabled'",
      ),
      ['0'],
    );
  });
}
