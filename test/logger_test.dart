import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:sqlite3/common.dart';

void main() {
  test('the errors are described without the data of the user', () {
    final errors = [
      SqliteException(
        787,
        'FOREIGN KEY constraint failed',
        null,
        'INSERT INTO "transactions" ("title", "value") VALUES (?, ?)',
        ['Secret', 4321.5],
      ),
      SqliteException(
        1,
        'near "Secret": syntax error',
        null,
        "INSERT INTO users VALUES ('it's Secret', 4321)",
      ),
      SqliteException(1, 'x', null, 'SELECT * FROM a WHERE value > 4321.5'),
      Exception(
        SqliteException(1, 'failed', null, 'SELECT ?', ['Secret', 4321]),
      ),
      const FormatException('Unexpected character', '{"title": Secret 4321'),
    ].map(Logger.withoutUserData).toList();

    for (final error in errors) {
      expect(error, isNot(contains('Secret')));
      expect(error, isNot(contains('4321')));
    }
    expect(errors.first, contains('SqliteException(787)'));
    expect(errors.first, contains('FOREIGN KEY constraint failed'));
    expect(errors.first, contains('INSERT INTO "transactions" ("title"'));
    expect(errors.last, contains('Unexpected character'));
  });

  test('other errors are described as they are', () {
    expect(Logger.withoutUserData(StateError('No element')), contains('No el'));
  });
}
