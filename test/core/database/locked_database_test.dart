import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../support/app_database.dart';

void main() {
  useAppDatabase();

  // The statement that failed would stay open, holding the data of before
  test('a database found locked does not stay locked', () async {
    final other = sqlite3.open(await db.databasePath);
    addTearDown(other.dispose);

    await expectLater(
      db.transaction(() async {
        await db.select(db.accounts).get();
        // Another connection, that writes what this one has already read
        other.execute(
          "INSERT OR REPLACE INTO appData VALUES ('introSeen', '1')",
        );
        // One that nothing else runs: running it again would free it
        await db.customStatement('UPDATE accounts SET name = ? WHERE id = ?', [
          'a',
          'b',
        ]);
      }),
      throwsA(anything),
    );

    // Alone and inside of a transaction
    await addAccount('after');
    await db.transaction(() async {
      await db.select(db.accounts).get();
      await addTransaction('after', -1, account: 'after');
    });
  });
}
