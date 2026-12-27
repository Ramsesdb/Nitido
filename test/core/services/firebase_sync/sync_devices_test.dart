import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/debt/debt_direction.enum.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/memory_cloud.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late MemoryCloud cloud;
  final opened = <Device>[];

  Future<Device> newDevice({bool isOwner = true, String uid = 'me'}) async {
    final device = await Device.create(cloud, isOwner: isOwner, uid: uid);
    opened.add(device);
    return device;
  }

  Future<void> syncAll(List<Device> devices) async {
    for (final device in devices) {
      final result = await device.sync.syncNow();
      expect(result.status, SyncStatus.done, reason: '$result');
    }
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cloud = MemoryCloud();
  });

  tearDown(() async {
    for (final device in opened) {
      await device.close();
    }
    opened.clear();
  });

  group('a new phone', () {
    /// One row in every table, with a value in every column.
    Future<void> fill(Device device) async {
      final db = device.db;

      await db
          .into(db.currencies)
          .insert(
            const CurrencyInDB(
              code: 'XYZ',
              symbol: 'X',
              name: 'Mine',
              decimalPlaces: 3,
              isDefault: false,
              type: 2,
            ),
          );
      // Its parent goes after it in alphabetical order
      await device.addCategory('z-parent');
      await device.addCategory('a-child', parent: 'z-parent');
      await db
          .into(db.tags)
          .insert(
            const TagInDB(
              id: 'tag',
              name: 'tag',
              color: 'ff0000',
              displayOrder: 7,
              description: 'description',
            ),
          );
      await db
          .into(db.accounts)
          .insert(
            (await _anyAccount(device)).copyWith(
              id: 'account',
              name: 'account',
              description: const Value('description'),
              color: const Value('00ff00'),
              closingDate: Value(DateTime(2030, 5, 6, 7)),
              trackedSince: Value(DateTime(2026, 6)),
              currencyId: 'XYZ',
              iban: const Value('iban'),
              swift: const Value('swift'),
            ),
          );
      await db
          .into(db.balanceCorrections)
          .insert(
            BalanceCorrectionInDB(
              id: 'correction',
              accountID: 'account',
              date: DateTime(2026, 6, 2, 3),
              balance: 123.5,
            ),
          );
      await db
          .into(db.debts)
          .insert(
            DebtInDB(
              id: 'debt',
              name: 'debt',
              type: DebtDirection.values.last,
              iconId: 'icon',
              currencyId: 'VES',
              initialAmount: 12.5,
              startDate: DateTime(2026),
              endDate: DateTime(2027),
            ),
          );
      await device.addTransaction(
        'recurrent',
        -30,
        'account',
        category: 'a-child',
        change: (transaction) => transaction.copyWith(
          title: const Value('rent'),
          notes: const Value('notes'),
          status: const Value(TransactionStatus.pending),
          debtId: const Value('debt'),
          isHidden: true,
          exchangeRateApplied: const Value(0.002),
          exchangeRateSource: const Value('bcv'),
          exchangeRateCurrency: const Value('USD'),
          modifiedAt: Value(DateTime(2026, 2)),
          locLatitude: const Value(1.5),
          locLongitude: const Value(2.5),
          locAddress: const Value('address'),
          intervalPeriod: const Value(Periodicity.month),
          intervalEach: const Value(2),
          endDate: Value(DateTime(2028)),
          remainingTransactions: const Value(4),
        ),
      );
      await device.addAccount('other');
      await device.addTransaction(
        'transfer',
        10,
        'account',
        to: 'other',
        change: (e) => e.copyWith(valueInDestiny: const Value(500)),
      );
      await db
          .into(db.transactionTags)
          .insert(
            const TransactionTag(transactionID: 'recurrent', tagID: 'tag'),
          );
      await db
          .into(db.exchangeRates)
          .insert(
            ExchangeRateInDB(
              id: 'rate',
              date: DateTime(2026, 3),
              currencyCode: 'VES',
              exchangeRate: 0.002,
              source: 'bcv',
            ),
          );
      // An old one, still in bolivars
      await db
          .into(db.exchangeRates)
          .insert(
            ExchangeRateInDB(
              id: 'old rate',
              date: DateTime(2026, 4),
              currencyCode: 'EUR',
              exchangeRate: 600,
              exchangeRateCurrency: 'VES',
            ),
          );

      for (final id in ['saved', 'budget', 'goal']) {
        await db
            .into(db.transactionFilterSets)
            .insert(
              TransactionFilterSetInDB(
                id: 'filter-$id',
                accountsIDs: const ['account'],
                categoriesIds: const ['a-child'],
                status: const [TransactionStatus.pending, null],
                minDate: DateTime(2026),
                maxDate: DateTime(2027),
                searchValue: 'search',
                transactionTypes: const [TransactionType.expense],
                minValue: 1,
                maxValue: 2.5,
                tagsIDs: const ['tag', null],
              ),
            );
      }
      await db
          .into(db.savedFilters)
          .insert(
            const SavedFilterInDB(
              id: 'saved',
              name: 'saved',
              displayOrder: 3,
              filterID: 'filter-saved',
            ),
          );
      for (final id in ['budget', 'budget with dates']) {
        final hasDates = id != 'budget';
        if (hasDates) {
          await db
              .into(db.transactionFilterSets)
              .insert(TransactionFilterSetInDB(id: 'filter-$id'));
        }
        await db
            .into(db.budgets)
            .insert(
              BudgetInDB(
                id: id,
                name: id,
                limitAmount: 100,
                intervalPeriod: hasDates ? null : Periodicity.week,
                startDate: hasDates ? DateTime(2026) : null,
                endDate: hasDates ? DateTime(2027) : null,
                filterID: 'filter-$id',
              ),
            );
      }
      await db
          .into(db.goals)
          .insert(
            GoalInDB(
              id: 'goal',
              name: 'goal',
              amount: 1000,
              initialAmount: 5,
              startDate: DateTime(2026),
              endDate: DateTime(2027),
              type: GoalType.values.last,
              filterID: 'filter-goal',
            ),
          );
      await db
          .into(db.userSettings)
          .insert(
            const UserSetting(
              settingKey: SettingKey.dashboardLayout,
              settingValue: '{"widgets": []}',
            ),
          );
    }

    test('has every column of every table', () async {
      final old = await newDevice();
      await fill(old);
      final upload = await old.sync.syncNow();
      expect(upload.isComplete, isTrue, reason: '$upload');
      expect(await old.pending(), 0);

      final phone = await newDevice();
      final download = await phone.sync.syncNow();
      expect(download.isComplete, isTrue, reason: '$download');
      expect(download.downloaded, greaterThan(10));

      for (final SyncTable(:table, :localColumns) in [
        ...SyncTable.of(old.db),
      ]) {
        Future<List<Map<String, Object?>>> rows(AppDB db) async => [
          for (final row
              in await db
                  .customSelect(
                    'SELECT * FROM ${table.actualTableName} '
                    'ORDER BY 1, 2',
                  )
                  .get())
            row.data,
        ];

        final expected = await rows(old.db);
        expect(await rows(phone.db), expected, reason: table.actualTableName);

        // If this fails there is a new column: give it a value in `fill`, to
        // know that it is synchronized
        for (final column in table.columnsByName.keys) {
          if (localColumns.contains(column)) continue;
          expect(
            expected.map((row) => row[column]),
            contains(isNotNull),
            reason: '${table.actualTableName}.$column is not being tested',
          );
        }
      }

      Future<List<String>> filters(AppDB db) async => [
        for (final row in await db.select(db.transactionFilterSets).get())
          '$row',
      ];
      expect(await filters(phone.db), unorderedEquals(await filters(old.db)));

      // And nobody has anything else to say
      cloud.documentsWritten = 0;
      await syncAll([old, phone, old]);
      expect(cloud.documentsWritten, 0);
    });

    test('has the categories that were never changed', () async {
      final old = await newDevice();
      // Created with the database, or by a version that did not upload them
      await old.addCategory('pve_e10', name: 'Fees');
      await old.db.customStatement('DELETE FROM syncPending');
      await old.addAccount('a');
      await old.addTransaction('t', -1, 'a', category: 'pve_e10');
      await old.sync.syncNow();

      final phone = await newDevice();
      await phone.sync.syncNow();
      expect((await phone.transaction('t')).categoryID, 'pve_e10');
    });

    test('takes the changes of the default categories and settings', () async {
      final old = await newDevice();
      await old.db.customStatement(
        "UPDATE categories SET name = 'Salary' WHERE id = 'C03'",
      );
      await old.db.customStatement(
        "INSERT INTO userSettings VALUES ('preferredCurrency', 'VES')",
      );
      await old.sync.syncNow();

      final phone = await newDevice();
      await phone.db.customStatement(
        "INSERT INTO userSettings VALUES ('preferredCurrency', 'USD')",
      );
      await phone.db.customStatement('DELETE FROM syncPending');
      await phone.sync.syncNow();

      expect(await _setting(phone, 'preferredCurrency'), 'VES');
      expect(await _categoryName(phone, 'C03'), 'Salary');
    });
  });

  group('two devices', () {
    late Device a, b;

    setUp(() async {
      a = await newDevice();
      await a.addAccount('account');
      await a.addTransaction('t', -10, 'account');
      b = await newDevice();
      await syncAll([a, b]);
    });

    Future<void> setValue(Device device, double value) =>
        device.db.customStatement(
          "UPDATE transactions SET value = ? WHERE id = 't'",
          [value],
        );

    test('send each other their changes', () async {
      await setValue(a, -20);
      await b.addTransaction('new', -1, 'account');
      await syncAll([a, b, a]);

      expect(await a.transactions(), {'t': -20, 'new': -1});
      expect(await b.transactions(), await a.transactions());
    });

    test('keep the change that has not been uploaded', () async {
      await setValue(a, -20);
      await a.sync.syncNow();
      await setValue(b, -30);
      await syncAll([b, a]);

      expect(await a.transactions(), {'t': -30});
      expect(await b.transactions(), {'t': -30});
    });

    test('empty what was emptied in the other one', () async {
      Future<void> write(String? notes) =>
          a.db.customStatement('UPDATE transactions SET notes = ?', [notes]);

      await write('old');
      await syncAll([a, b]);
      expect((await b.transaction('t')).notes, 'old');

      await write(null);
      await syncAll([a, b]);
      expect((await b.transaction('t')).notes, isNull);
    });

    test('turn an expense into a transfer', () async {
      await a.addAccount('savings');
      await a.db.customStatement(
        "UPDATE transactions SET type = 'T', value = 10, categoryID = NULL, "
        "receivingAccountID = 'savings'",
      );
      await syncAll([a, b]);
      expect((await b.transaction('t')).receivingAccountID, 'savings');
    });

    test('delete the same, and it does not come back', () async {
      await a.delete(a.db.transactions, 't');
      await syncAll([a, b]);
      expect(await b.transactions(), isEmpty);

      await b.sync.uploadEverything();
      await a.sync.downloadEverything();
      expect(await a.transactions(), isEmpty);
      expect(cloud.ids('transactions'), isEmpty);
    });

    test('delete an account with its transactions', () async {
      await a.delete(a.db.accounts, 'account');
      final result = await a.sync.syncNow();
      expect(cloud.ids('transactions'), isEmpty);
      expect(result.skipped, 0);

      await syncAll([b, a]);
      for (final device in [a, b, await newDevice()]) {
        await device.sync.syncNow();
        expect(await device.accounts(), isEmpty);
        expect(await device.transactions(), isEmpty);
      }
    });

    test(
      'also delete from the cloud what the other one did not know',
      () async {
        await b.addTransaction('of b', -1, 'account');
        await b.sync.syncNow();
        await a.delete(a.db.accounts, 'account');
        // Uploads without having downloaded the one of b
        cloud.onRead = (_) async {};
        await a.sync.syncNow();
        await syncAll([b, a]);

        expect(await b.accounts(), isEmpty);
        expect(cloud.ids('transactions'), isEmpty);
      },
    );

    test('keep a deleted account if there is something new in it', () async {
      await a.delete(a.db.accounts, 'account');
      await a.sync.syncNow();

      await b.addTransaction('new', -5, 'account');
      await syncAll([b, a]);

      for (final device in [a, b]) {
        expect(await device.accounts(), {'account': 'account USD'});
        expect(await device.transactions(), {'new': -5});
      }
    });

    Future<void> correct(Device device, String id, double balance) => device.db
        .into(device.db.balanceCorrections)
        .insert(
          BalanceCorrectionInDB(
            id: id,
            accountID: 'account',
            date: DateTime(2026, 2, int.parse(id)),
            balance: balance,
          ),
        );

    Future<Map<String, double>> corrections(Device device) async => {
      for (final row
          in await device.db.select(device.db.balanceCorrections).get())
        row.id: row.balance,
    };

    test('keep every balance correction, and remove them', () async {
      await correct(a, '1', 100);
      await correct(b, '2', 200);
      await syncAll([a, b, a]);

      for (final device in [a, b]) {
        expect(await corrections(device), {'1': 100, '2': 200});
      }

      await b.delete(b.db.balanceCorrections, '2');
      await syncAll([b, a]);
      for (final device in [a, b, await newDevice()]) {
        await device.sync.syncNow();
        expect(await corrections(device), {'1': 100});
      }
    });

    test('delete an account with its balance corrections', () async {
      await correct(a, '1', 100);
      await syncAll([a, b]);

      await a.delete(a.db.accounts, 'account');
      await syncAll([a, b, a]);

      for (final device in [a, b, await newDevice()]) {
        await device.sync.syncNow();
        expect(await device.accounts(), isEmpty);
        expect(await corrections(device), isEmpty);
      }
      expect(cloud.ids('balanceCorrections'), isEmpty);
    });

    test(
      'remove the corrections of an account that an old phone deleted',
      () async {
        await correct(a, '1', 100);
        await syncAll([a, b]);

        // Without this collection, it only deletes what it knows of the account
        await cloud.write([
          for (final (collection, id) in [
            ('accounts', 'account'),
            ('transactions', 't'),
          ])
            (
              collection: collection,
              id: id,
              data: {'id': id, 'deleted': true, 'device': 'old'},
            ),
        ]);
        await syncAll([a, b]);

        expect(await a.accounts(), isEmpty);
        expect(cloud.ids('balanceCorrections'), isEmpty);
      },
    );

    test('keep a deleted account if its balance was corrected', () async {
      await a.delete(a.db.accounts, 'account');
      await a.sync.syncNow();

      await correct(b, '1', 100);
      await syncAll([b, a]);

      for (final device in [a, b]) {
        expect(await device.accounts(), {'account': 'account USD'});
        expect(await corrections(device), {'1': 100});
      }
    });

    test('move the transactions of a deleted category', () async {
      await a.addCategory('old');
      await a.addTag('tag');
      await a.db.customStatement("UPDATE transactions SET categoryID = 'old'");
      await a.db.customStatement(
        "INSERT INTO transactionTags VALUES ('t', 'tag')",
      );
      await syncAll([a, b]);

      await a.db.customStatement("UPDATE transactions SET categoryID = 'C19'");
      await a.delete(a.db.categories, 'old');
      // With the name of the deleted one
      await a.addCategory('new', name: 'old');
      await syncAll([a, b]);

      expect((await b.transaction('t')).categoryID, 'C19');
      expect(await _categoryName(b, 'new'), 'old');
      expect(await b.db.select(b.db.transactionTags).get(), hasLength(1));
    });

    test('remove the tag of a transaction', () async {
      await a.addTag('tag_1');
      await a.db.customStatement(
        "INSERT INTO transactionTags VALUES ('t', 'tag_1')",
      );
      await syncAll([a, b]);
      expect(await b.db.select(b.db.transactionTags).get(), hasLength(1));

      await a.db.customStatement('DELETE FROM transactionTags');
      await syncAll([a, b, a]);
      expect(await b.db.select(b.db.transactionTags).get(), isEmpty);
      expect(await a.db.select(a.db.transactionTags).get(), isEmpty);
    });

    test('keep what is written while downloading', () async {
      await setValue(b, -99);
      await b.addTransaction('new', -1, 'account');
      await b.sync.syncNow();

      cloud.onRead = (collection) async {
        if (collection == 'transactions') await setValue(a, -50);
      };
      await a.sync.syncNow();
      cloud.onRead = null;
      await b.sync.syncNow();

      expect(await a.transactions(), {'t': -50, 'new': -1});
      expect(await b.transactions(), await a.transactions());
    });

    test('only read what is new', () async {
      await syncAll([a, b, a, b]);

      cloud
        ..documentsRead = 0
        ..documentsWritten = 0;
      await syncAll([a, b]);
      expect(cloud.documentsRead, 0);
      expect(cloud.documentsWritten, 0);

      await setValue(b, -3);
      await syncAll([b, a]);
      expect(cloud.documentsRead, 1);
    });

    test('have one manual rate for each day', () async {
      Future<void> addRate(
        Device device,
        String id,
        double rate,
        String source,
      ) => device.db
          .into(device.db.exchangeRates)
          .insert(
            ExchangeRateInDB(
              id: id,
              date: DateTime(2026, 5, 5, 10),
              currencyCode: 'VES',
              exchangeRate: rate,
              source: source,
            ),
          );
      await addRate(b, 'bcv-b', 0.02, 'bcv');
      await addRate(b, 'manual-b', 0.03, 'manual');
      await b.sync.syncNow();
      await addRate(a, 'bcv-a', 0.02, 'bcv');
      await addRate(a, 'manual-a', 0.01, 'manual');
      await a.db.customStatement('DELETE FROM syncPending');
      await a.sync.syncNow();

      expect(
        {
          for (final rate in await a.db.select(a.db.exchangeRates).get())
            rate.id: rate.exchangeRate,
        },
        {'bcv-a': 0.02, 'manual-a': 0.03},
      );
    });
  });

  group('without connection', () {
    test('waits, and does not lose the deleted ones', () async {
      final device = await newDevice();
      await device.addAccount('account');
      await device.addTransaction('t', -1, 'account');
      await device.sync.syncNow();

      cloud.isOffline = true;
      await device.delete(device.db.transactions, 't');
      final result = await device.sync.syncNow();
      expect(result.status, SyncStatus.offline);
      expect(await device.pending(), 1);
      expect(await device.sync.peekCloud(), CloudContent.offline);

      cloud.isOffline = false;
      expect((await device.sync.syncNow()).status, SyncStatus.done);
      expect(cloud.ids('transactions'), isEmpty);
      expect(await device.transactions(), isEmpty);
    });

    test('goes on from where it was cut', () async {
      final device = await newDevice();
      await device.addAccount('account');
      for (var i = 0; i < 1000; i++) {
        await device.addTransaction('$i', -1, 'account');
      }

      cloud.writesLeft = 1;
      final cut = await device.sync.syncNow();
      expect(cut.status, SyncStatus.offline);
      final uploaded = cloud.documentsWritten;
      expect(uploaded, inInclusiveRange(1, 500));

      cloud.writesLeft = null;
      expect((await device.sync.syncNow()).status, SyncStatus.done);
      expect(cloud.ids('transactions'), hasLength(1000));
      // The ones of the first batch were not repeated
      expect(cloud.documentsWritten, 1000 + 1 + 2);
    });

    test('a first download that fails does not leave anything', () async {
      final old = await newDevice();
      await old.addAccount('account');
      await old.sync.syncNow();

      final phone = await newDevice();
      cloud.onRead = (collection) async {
        if (collection == 'transactions') throw StateError('broken');
      };
      expect((await phone.sync.syncNow()).status, SyncStatus.failed);
      expect(await phone.accounts(), isEmpty);

      cloud.onRead = null;
      await phone.sync.syncNow();
      expect(await phone.accounts(), isNotEmpty);
    });
  });

  test('what changes while it is uploaded is uploaded again', () async {
    final device = await newDevice();
    await device.addAccount('account');
    await device.sync.syncNow();

    await device.addTransaction('t', -1, 'account');
    var isFirst = true;
    cloud.rejects = (document) {
      if (isFirst) {
        isFirst = false;
        // Not awaited: it runs just after the write
        device.db
            .customStatement('UPDATE transactions SET value = -2')
            .ignore();
      }
      return false;
    };
    await device.sync.syncNow();
    await device.sync.syncNow();
    expect(cloud['transactions/t']!['value'], -2);
  });

  test('a rejected document does not stop the rest', () async {
    final device = await newDevice();
    await device.addAccount('account');
    await device.addTransaction('bad', -1, 'account');
    await device.addTransaction('good', -1, 'account');
    cloud.rejects = (document) => document.id == 'bad';

    final result = await device.sync.syncNow();
    expect(result.rejected, 1);
    expect(result.isComplete, isFalse);
    expect(cloud.ids('transactions'), {'good'});
    expect(await device.pending(), 1);
  });

  group('with the same name', () {
    test('no account is lost', () async {
      final a = await newDevice();
      await a.addAccount('a1', name: 'Savings', currency: 'VES');
      await a.addTransaction('in a', 90000, 'a1', category: 'C03');
      await a.sync.syncNow();

      final b = await newDevice();
      await b.addAccount('b1', name: 'Savings', iniValue: 500);
      await b.addAccount('b2');
      await b.addTransaction('transfer', 200, 'b2', to: 'b1');
      await syncAll([b, a, b, a]);

      expect(await b.accounts(), {
        'a1': 'Savings (2) VES',
        'b1': 'Savings USD',
        'b2': 'b2 USD',
      });
      expect(await b.transactions(), {'in a': 90000, 'transfer': 200});
      expect(await a.accounts(), {
        'a1': 'Savings VES',
        'b1': 'Savings (2) USD',
        'b2': 'b2 USD',
      });
      expect(await a.transactions(), await b.transactions());
    });

    test('two accounts of the cloud are two here', () async {
      final a = await newDevice();
      await a.addAccount('a1', name: 'Bank', currency: 'VES', iniValue: 12000);
      await a.addTransaction('t', -500, 'a1');
      await a.sync.syncNow();
      cloud.put('accounts', 'b1', {
        ...cloud['accounts/a1']!,
        'id': 'b1',
        'iniValue': 0,
      });

      final phone = await newDevice();
      final result = await phone.sync.syncNow();
      expect(result.isComplete, isTrue);
      expect((await phone.accounts()).values, {'Bank VES', 'Bank (2) VES'});
      expect((await phone.transaction('t')).accountID, 'a1');
    });

    test('an account that was never used is replaced', () async {
      final a = await newDevice();
      await a.addAccount('a1', name: 'Cash', iniValue: 50);
      await a.sync.syncNow();

      final b = await newDevice();
      await b.addAccount('b1', name: 'Cash');
      await syncAll([b, a]);
      expect(await b.accounts(), {'a1': 'Cash USD'});
      expect(await a.accounts(), {'a1': 'Cash USD'});
      expect(cloud.ids('accounts'), {'a1'});
    });

    test('an account with a corrected balance is not replaced', () async {
      final a = await newDevice();
      await a.addAccount('a1', name: 'Cash', iniValue: 50);
      await a.sync.syncNow();

      final b = await newDevice();
      await b.addAccount('b1', name: 'Cash');
      await b.db
          .into(b.db.balanceCorrections)
          .insert(
            BalanceCorrectionInDB(
              id: 'correction',
              accountID: 'b1',
              date: DateTime(2026, 2),
              balance: 30,
            ),
          );
      await syncAll([b, a]);

      expect((await b.accounts()).keys, unorderedEquals(['a1', 'b1']));
      expect(
        (await a.db.select(a.db.balanceCorrections).getSingle()).accountID,
        'b1',
      );
    });

    test('a category is the same one', () async {
      // The app was in English in one of them, and in Spanish in the other one
      final a = await newDevice();
      await a.addAccount('account');
      await a.addCategory('of a', name: 'Food');
      await a.addCategory('child', name: 'Fruit', parent: 'of a');
      await a.addTag('tag a', name: 'Trip');
      await a.addTransaction('t', -1, 'account', category: 'of a');
      await a.db.customStatement(
        "INSERT INTO transactionTags VALUES ('t', 'tag a')",
      );
      await a.sync.syncNow();

      final b = await newDevice();
      await b.addCategory('of b', name: 'Food');
      await b.addTag('tag b', name: 'Trip');
      expect((await b.sync.syncNow()).isComplete, isTrue);
      expect((await b.transaction('t')).categoryID, 'of b');
      expect(
        (await b.db.select(b.db.transactionTags).get()).single.tagID,
        'tag b',
      );

      // It is remembered later too
      await a.addTransaction('t2', -1, 'account', category: 'of a');
      await syncAll([a, b]);
      expect((await b.transaction('t2')).categoryID, 'of b');

      await a.db.customStatement('DELETE FROM transactionTags');
      await syncAll([a, b]);
      expect(await b.db.select(b.db.transactionTags).get(), isEmpty);

      // And a third phone gets everything
      final c = await newDevice();
      expect((await c.sync.syncNow()).isComplete, isTrue);
      expect(await c.transactions(), await a.transactions());
    });

    test('an income category is not an expense one', () async {
      final a = await newDevice();
      await a.addCategory('of a', name: 'Other', type: CategoryType.I);
      await a.sync.syncNow();
      final b = await newDevice();
      await b.addCategory('of b', name: 'Other');
      await b.sync.syncNow();
      expect(await _categoryName(b, 'of a'), 'Other (2)');
    });
  });

  group('what can not be saved', () {
    test('does not stop the rest, and is tried again', () async {
      final phone = await newDevice();
      cloud
        ..put('accounts', 'unreadable', {'id': 'unreadable'})
        ..put('transactions', 't', {
          'id': 't',
          'device': 'x',
          'date': '2026-01-01T00:00:00.000',
          'accountID': 'late',
          'categoryID': 'C19',
          'type': 'expense',
          'value': -5000,
        });
      await phone.addAccount('mine');

      final result = await phone.sync.syncNow();
      expect(result.status, SyncStatus.done);
      expect(result.skipped, 2);
      expect(await phone.accounts(), {'mine': 'mine USD'});
      expect(cloud.ids('accounts'), contains('mine'));

      // Another phone uploads it at last
      final other = await newDevice();
      await other.addAccount('late', currency: 'VES');
      await syncAll([other, phone]);
      expect(await phone.transactions(), {'t': -5000});
      expect((await phone.accounts())['late'], 'late VES');
    });

    test('gets a category of its type until the real one arrives', () async {
      final a = await newDevice();
      await a.addAccount('account');
      await a.addCategory('mine');
      await a.addTransaction('expense', -1, 'account', category: 'mine');
      await a.addTransaction('income', 1, 'account', category: 'mine');
      await a.sync.syncNow();
      final category = cloud['categories/mine']!;
      await cloud.delete('categories', ['mine']);

      final phone = await newDevice();
      await phone.sync.syncNow();
      expect((await phone.transaction('expense')).categoryID, 'C19');
      expect((await phone.transaction('income')).categoryID, 'C03');

      // Without uploading the one that it has for now
      await phone.sync.uploadEverything();
      expect(cloud['transactions/expense']!['categoryID'], 'mine');

      cloud.clock += 1000000;
      cloud.put('categories', 'mine', category);
      await phone.sync.syncNow();
      expect((await phone.transaction('expense')).categoryID, 'mine');
    });

    test('is not repeated over what the user wrote later', () async {
      final a = await newDevice();
      await a.addAccount('account');
      await a.addTransaction('t', -1, 'account');
      await a.sync.syncNow();
      cloud.put('transactions', 't', {
        ...cloud['transactions/t']!,
        'categoryID': 'unknown',
      });

      final phone = await newDevice();
      await phone.sync.syncNow();
      await phone.db.customStatement('UPDATE transactions SET value = -7');
      await syncAll([phone, phone]);
      expect(await phone.transactions(), {'t': -7});
    });
  });

  group('settings', () {
    test('only go up if they are not of the device', () async {
      final device = await newDevice();
      for (final key in SettingKey.values) {
        await device.db.customStatement(
          'INSERT INTO userSettings VALUES (?, ?)',
          [key.name, '1'],
        );
      }
      await device.sync.syncNow();

      expect(
        cloud.ids('userSettings'),
        containsAll([
          'preferredCurrency',
          'currencyMode',
          'secondaryCurrency',
          'dashboardLayout',
          'autoBackupFrequency',
          'autoBackupKeep',
        ]),
      );
      for (final key in [
        SettingKey.firebaseSyncEnabled,
        SettingKey.biometricEnabled,
        SettingKey.hiddenModeEnabled,
        SettingKey.privateMode,
        SettingKey.autoImportEnabled,
        SettingKey.smsImportEnabled,
        SettingKey.notifListenerEnabled,
        SettingKey.binanceApiEnabled,
        SettingKey.aiParsedBanks,
        SettingKey.autoImportLastPollSms,
        SettingKey.autoBackupEnabled,
        SettingKey.autoBackupFolder,
        SettingKey.pendingReminders,
        SettingKey.reviewReminder,
        SettingKey.remindersTime,
      ]) {
        expect(cloud.ids('userSettings'), isNot(contains(key.name)));
      }
      expect(await device.pending(), 0);
    });

    test('are the ones that were changed last', () async {
      final a = await newDevice();
      final b = await newDevice();
      Future<void> set(Device device, String key, String value) =>
          device.db.customStatement(
            'INSERT OR REPLACE INTO userSettings VALUES (?, ?)',
            [key, value],
          );

      await set(a, 'themeMode', 'system');
      await set(a, 'preferredCurrency', 'USD');
      await syncAll([a, b]);

      await set(a, 'preferredCurrency', 'VES');
      await set(b, 'themeMode', 'dark');
      await syncAll([a, b, a]);

      for (final device in [a, b]) {
        expect(await _setting(device, 'themeMode'), 'dark');
        expect(await _setting(device, 'preferredCurrency'), 'VES');
      }
    });

    test('of a newer version do not break anything', () async {
      final device = await newDevice();
      await device.db.customStatement(
        "INSERT INTO userSettings VALUES ('fromTheFuture', '1')",
      );
      cloud.put('userSettings', 'alsoFuture', {
        'id': 'alsoFuture',
        'device': 'x',
        'settingKey': 'alsoFuture',
        'settingValue': '1',
      });
      expect((await device.sync.syncNow()).isComplete, isTrue);
    });
  });

  group('the owner', () {
    test('is the only one that can synchronize', () async {
      final device = await newDevice(isOwner: false);
      await device.addAccount('account');
      expect((await device.sync.syncNow()).status, SyncStatus.notOwner);
      expect(cloud.ids('accounts'), isEmpty);

      await device.sync.claimOwnership();
      expect(await device.sync.ownerUid, 'me');
      expect((await device.sync.syncNow()).status, SyncStatus.done);
      expect(cloud.ids('accounts'), {'account'});

      final otherCloud = MemoryCloud();
      device
        ..clouds['other'] = otherCloud
        ..uid = 'other';
      await device.addAccount('more');
      for (final action in [
        device.sync.syncNow,
        device.sync.uploadEverything,
        device.sync.downloadEverything,
      ]) {
        expect((await action()).status, SyncStatus.notOwner);
      }
      expect(otherCloud.documentsWritten, 0);
      expect(cloud.ids('accounts'), {'account'});

      device.uid = null;
      expect((await device.sync.syncNow()).status, SyncStatus.signedOut);
      expect(await device.sync.claimOwnership(), isFalse);
    });

    test('can change, without taking the changes of the other', () async {
      final device = await newDevice();
      await device.addAccount('account');
      await device.addAccount('deleted');
      await device.sync.syncNow();
      await device.delete(device.db.accounts, 'deleted');

      final otherCloud = MemoryCloud()
        ..put('accounts', 'deleted', cloud['accounts/deleted']!);
      device
        ..clouds['other'] = otherCloud
        ..uid = 'other';
      await device.sync.claimOwnership();
      expect((await device.sync.syncNow()).status, SyncStatus.done);

      expect(otherCloud.ids('accounts'), {'account', 'deleted'});
      expect((await device.accounts()).keys, {'account', 'deleted'});
    });

    test('can delete the data of the device, but not of the cloud', () async {
      final device = await newDevice();
      await device.addAccount('account');
      await device.addTransaction('t', -1, 'account');
      await device.sync.syncNow();

      await device.sync.forgetLocalData(
        () => device.db.delete(device.db.accounts).go(),
      );
      expect(await device.transactions(), isEmpty);
      expect(await device.sync.ownerUid, isNull);

      await device.sync.claimOwnership();
      await device.sync.syncNow();
      expect(cloud.ids('accounts'), {'account'});
      expect(await device.transactions(), {'t': -1});
    });
  });

  test('does nothing if the user turned it off', () async {
    final device = await newDevice();
    await device.addAccount('account');
    await device.db.customStatement(
      "INSERT INTO userSettings VALUES ('firebaseSyncEnabled', '0')",
    );
    expect((await device.sync.syncNow()).status, SyncStatus.disabled);
    expect(cloud.documentsWritten, 0);
  });

  group('a restored backup', () {
    late Device device;

    /// The device has the data of before, and the cloud what came later.
    setUp(() async {
      device = await newDevice();
      await device.addAccount('account');
      await device.addTransaction('old', -1, 'account');
      await device.addTransaction('deleted later', -2, 'account');
      await device.sync.syncNow();
      final backup = [
        for (final table in ['appData', 'syncPending'])
          (table, await device.db.customSelect('SELECT * FROM $table').get()),
      ];

      await device.delete(device.db.transactions, 'deleted later');
      await device.db.customStatement('UPDATE transactions SET value = -10');
      await device.addTransaction('new', -3, 'account');
      await device.sync.syncNow();

      await device.db.transaction(() async {
        for (final (table, rows) in backup) {
          await device.db.customStatement('DELETE FROM $table');
          for (final row in rows) {
            await device.db.customStatement(
              'INSERT INTO $table VALUES '
              '(${row.data.values.map((_) => '?').join(', ')})',
              row.data.values.toList(),
            );
          }
        }
        await device.db.customStatement(
          "INSERT INTO appData VALUES ('syncApplying', '1')",
        );
        await device.delete(device.db.transactions, 'new');
        await device.db.customStatement('UPDATE transactions SET value = -1');
        await device.addTransaction('deleted later', -2, 'account');
        await device.db.customStatement(
          "DELETE FROM appData WHERE appDataKey = 'syncApplying'",
        );
      });
    });

    test('is not undone alone', () async {
      expect((await device.sync.syncNow()).status, SyncStatus.restoredBackup);
      expect(await device.transactions(), {'old': -1, 'deleted later': -2});
      expect(cloud.ids('transactions'), {'old', 'new'});
    });

    test('can replace the cloud', () async {
      final other = await newDevice();
      await other.sync.syncNow();

      final result = await device.sync.replaceCloudWithLocal();
      expect(result.status, SyncStatus.done);
      await syncAll([device, other]);

      for (final each in [device, other]) {
        expect(await each.transactions(), {'old': -1, 'deleted later': -2});
      }
      expect(cloud.ids('transactions'), {'old', 'deleted later'});
    });

    test('can be replaced by the cloud', () async {
      final result = await device.sync.downloadEverything();
      expect(result.status, SyncStatus.done);
      expect(await device.transactions(), {'old': -10, 'new': -3});
      expect((await device.sync.syncNow()).status, SyncStatus.done);
    });
  });

  test('knows if there is something in the cloud', () async {
    final device = await newDevice();
    expect(await device.sync.peekCloud(), CloudContent.empty);

    await device.addAccount('account');
    await device.sync.syncNow();
    expect(await device.sync.peekCloud(), CloudContent.hasData);

    await device.delete(device.db.accounts, 'account');
    await device.sync.syncNow();
    expect(await device.sync.peekCloud(), CloudContent.empty);

    device.uid = null;
    expect(await device.sync.peekCloud(), CloudContent.signedOut);
  });

  test('tells its state', () async {
    final device = await newDevice();
    await device.addAccount('account');
    expect((await device.sync.watchState().first).pending, 1);

    await device.sync.syncNow();
    final state = await device.sync.watchState().first;
    expect(state.pending, 0);
    expect(state.isRunning, isFalse);
    expect(state.lastResult!.uploaded, greaterThan(0));
    expect(
      DateTime.now().difference(state.lastSuccess!),
      lessThan(const Duration(minutes: 1)),
    );
  });

  test(
    'downloads thousands of transactions in one go',
    () async {
      final a = await newDevice();
      await a.addAccount('account');
      await a.db.batch((batch) {
        for (var i = 0; i < 5000; i++) {
          batch.insert(
            a.db.transactions,
            TransactionInDB(
              id: '$i',
              date: DateTime(2026),
              accountID: 'account',
              categoryID: 'C19',
              value: -1,
              type: TransactionType.expense,
              isHidden: false,
              createdAt: DateTime(2026),
            ),
          );
        }
      });
      await a.sync.syncNow();

      final phone = await newDevice();
      var notifications = 0;
      final subscription = phone.db
          .tableUpdates(TableUpdateQuery.onTable(phone.db.transactions))
          .listen((_) => notifications++);
      addTearDown(subscription.cancel);

      await phone.sync.syncNow();
      expect(await phone.transactions(), hasLength(5000));
      expect(notifications, 1);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test('the triggers cover every table that can be uploaded', () async {
    final db = AppDB.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final triggers = {
      for (final row
          in await db
              .customSelect(
                "SELECT name FROM sqlite_master WHERE type = 'trigger'",
              )
              .get())
        row.read<String>('name'),
    };

    for (final table in SyncTable.of(db)) {
      for (final operation in ['insert', 'update', 'delete']) {
        expect(triggers, contains('sync_${table.collection}_$operation'));
      }
    }
  });
}

Future<AccountInDB> _anyAccount(Device device) async {
  await device.addAccount('any');
  final account = await device.db.select(device.db.accounts).getSingle();
  await device.delete(device.db.accounts, 'any');
  return account;
}

Future<String?> _setting(Device device, String key) => device.db
    .customSelect(
      'SELECT settingValue FROM userSettings WHERE settingKey = ?',
      variables: [Variable.withString(key)],
    )
    .map((row) => row.read<String?>('settingValue'))
    .getSingle();

Future<String> _categoryName(Device device, String id) => (device.db.select(
  device.db.categories,
)..where((row) => row.id.equals(id))).map((row) => row.name).getSingle();
