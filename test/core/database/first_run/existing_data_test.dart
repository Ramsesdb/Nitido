import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';

import '_support.dart';

void main() {
  useUnfinishedDatabase([
    "INSERT INTO appData VALUES ('dbVersion', '30')",
    'INSERT INTO currencies '
        '(code, symbol, name, decimalPlaces, isDefault, type) '
        "VALUES ('USD', '\$', 'Dollar', 2, 1, 0)",
    'INSERT INTO categories (id, name, iconId, color, type, displayOrder) '
        "VALUES ('mine', 'Mine', 'work', '1565C0', 'E', 10)",
    'INSERT INTO accounts '
        '(id, name, iniValue, date, type, iconId, displayOrder, currencyId) '
        "VALUES ('a', 'a', 5, '2024-01-01', 'normal', 'wallet', 0, 'USD')",
  ]);

  test('a database with user data is never emptied', () async {
    final db = AppDB.instance;

    expect((await db.select(db.accounts).get()).single.iniValue, 5);
    expect((await db.select(db.categories).get()).single.id, 'mine');
  });
}
