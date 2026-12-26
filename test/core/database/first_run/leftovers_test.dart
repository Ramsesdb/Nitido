import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';

import '_support.dart';

void main() {
  useUnfinishedDatabase([
    "INSERT INTO userSettings VALUES ('avatar', 'man')",
    "INSERT INTO appData VALUES ('introSeen', '0')",
    'INSERT INTO categories (id, name, iconId, color, type, displayOrder) '
        "VALUES ('C01', 'Salary', 'work', '1565C0', 'I', 10)",
  ]);

  test('the app opens after a first run that was interrupted', () async {
    final db = AppDB.instance;

    expect(await db.select(db.currencies).get(), hasLength(greaterThan(100)));
    expect(await db.select(db.userSettings).get(), hasLength(greaterThan(10)));

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data.values.single, db.schemaVersion);
  });
}
