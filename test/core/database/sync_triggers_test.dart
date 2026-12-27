import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';

import '../../support/app_database.dart';

/// Everything that has changed, as `collection/id`.
Future<Set<String>> pending() async => {
  for (final row in await db.select(db.syncPending).get())
    '${row.collection}/${row.docId}',
};

Future<void> uploadEverything() =>
    db.customStatement('DELETE FROM syncPending');

Future<void> addTag(String id, {String? name}) => db
    .into(db.tags)
    .insert(
      TagInDB(id: id, name: name ?? id, color: 'ff0000', displayOrder: 0),
      mode: InsertMode.insertOrReplace,
    );

void main() {
  useAppDatabase();

  setUp(() async {
    await db.delete(db.tags).go();
    await uploadEverything();
  });

  test('remember what is deleted in cascade', () async {
    await addAccount('a');
    await addAccount('b');
    await addTransaction('expense', -1, account: 'a');
    await addTransaction('received', 1, account: 'b', to: 'a');
    await addTransaction('other', 1, account: 'b');
    await addTag('tag');
    await db
        .into(db.transactionTags)
        .insert(const TransactionTag(transactionID: 'expense', tagID: 'tag'));
    await db
        .into(db.balanceCorrections)
        .insert(
          BalanceCorrectionInDB(
            id: 'correction',
            accountID: 'a',
            date: DateTime(2026),
            balance: 10,
          ),
        );
    expect(await pending(), contains('balanceCorrections/correction'));
    await uploadEverything();

    await db
        .update(db.balanceCorrections)
        .write(const BalanceCorrectionsCompanion(balance: Value(20)));
    expect(await pending(), {'balanceCorrections/correction'});
    await uploadEverything();

    await (db.delete(db.accounts)..where((a) => a.id.equals('a'))).go();

    expect(await pending(), {
      'accounts/a',
      'transactions/expense',
      'transactions/received',
      'transactionTags/expense_tag',
      'balanceCorrections/correction',
    });
  });

  test('remember what is replaced or changed with plain SQL', () async {
    await addTag('old', name: 'Trip');
    await uploadEverything();

    // Has the same name, so the other one is deleted
    await addTag('new', name: 'Trip');
    expect(await pending(), {'tags/old', 'tags/new'});

    await uploadEverything();
    await db.customStatement("UPDATE tags SET color = '000000'");
    expect(await pending(), {'tags/new'});
  });

  test('give another number to what changes again', () async {
    Future<int> seq() async =>
        (await db.select(db.syncPending).getSingle()).seq;

    await addTag('tag');
    final first = await seq();
    // The policy of the statement must not reach the trigger
    await db.customStatement("UPDATE OR IGNORE tags SET color = '000000'");
    expect(await seq(), greaterThan(first));
  });

  test('do nothing if the change is undone', () async {
    await expectLater(
      db.transaction(() async {
        await addTag('tag');
        throw StateError('undo');
      }),
      throwsStateError,
    );
    expect(await pending(), isEmpty);
  });

  test('do nothing while the changes come from the cloud', () async {
    await db.customStatement(
      "INSERT INTO appData VALUES ('syncApplying', '1')",
    );
    await addTag('tag');
    await db.customStatement(
      "DELETE FROM appData WHERE appDataKey = 'syncApplying'",
    );
    expect(await pending(), isEmpty);
  });

  test('watch the settings and the filters', () async {
    await UserSettingService.instance.setItem(SettingKey.themeMode, 'dark');
    await UserSettingService.instance.setItem(SettingKey.themeMode, 'light');
    expect(await pending(), {'userSettings/themeMode'});

    await db
        .into(db.transactionFilterSets)
        .insert(const TransactionFilterSetInDB(id: 'filter'));
    await db
        .into(db.savedFilters)
        .insert(
          const SavedFilterInDB(
            id: 'saved',
            name: 'saved',
            displayOrder: 0,
            filterID: 'filter',
          ),
        );
    await uploadEverything();

    await db
        .update(db.transactionFilterSets)
        .write(const TransactionFilterSetsCompanion(searchValue: Value('x')));
    expect(await pending(), {'savedFilters/saved'});

    await uploadEverything();
    await db.delete(db.transactionFilterSets).go();
    expect(await pending(), {'savedFilters/saved'});
  });
}
