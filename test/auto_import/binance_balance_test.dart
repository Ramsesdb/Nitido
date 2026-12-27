import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/core/services/auto_import/binance/binance_balance.dart';
import 'package:nitido/core/services/auto_import/review/imported_transaction.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/app_database.dart';
import '../support/file_picker.dart';
import 'support/catch_up.dart';
import 'support/fake_binance.dart';
import 'support/fake_listener.dart';

void main() {
  useAppDatabase();

  late FakeBinance binance;
  final now = DateTime.now();

  setUp(() async {
    await db.delete(db.appData).go();
    SharedPreferences.setMockInitialValues({});
    binance = FakeBinance()..spotUsdt = 100;
    await addAccount('Binance');
    await addAccount('bank', iniValue: 500);
  });

  Future<double> balance([String id = 'Binance']) => AccountService.instance
      .getAccountsMoney(accountIds: [id], convertToPreferredCurrency: false)
      .first;

  Future<Object?> poll() async => (await binance.createSource()).poll();

  test('movements that Binance already counts are not added again', () async {
    expect(await poll(), isNull);
    expect(await balance(), 100);

    binance.spotUsdt = 150;
    await poll();
    await addTransaction('t1', 50, account: 'bank', to: 'Binance');
    await poll();
    expect(await balance(), 150);
    expect(await balance('bank'), 450);

    binance.spotUsdt = 130;
    await addTransaction('t2', -20, account: 'Binance');
    await poll();
    expect(await balance(), 130);
  });

  test(
    'a movement accepted from Binance does not change the balance',
    () async {
      await poll();
      final sync = BinanceBalance(db);

      Future<void> add(String id, double value, DateTime date) =>
          sync.addMovement(
            accountIds: {'Binance'},
            date: date,
            save: () =>
                addTransaction(id, value, account: 'Binance', date: date),
          );

      await add('old', -30, now.subtract(const Duration(days: 3)));
      expect(await balance(), 100);

      // Binance has not told a balance with this one yet
      final later = now.add(const Duration(seconds: 30));
      await add('new', -10, later);
      final saved = await db.select(db.accounts).get();
      expect(saved.firstWhere((a) => a.id == 'Binance').iniValue, 130);
    },
  );

  test('an account of the user is only adjusted if they ask', () async {
    await addTransaction('t1', 80, account: 'Binance');
    await poll();
    expect(await balance(), 80);

    final source = await binance.createSource();
    expect(await source.syncBalance(force: true), isTrue);
    expect(await balance(), 100);

    // And from then on it follows Binance
    binance.spotUsdt = 90;
    await poll();
    expect(await balance(), 90);
  });

  test('an initial value written by the user is not replaced', () async {
    await (db.update(db.accounts)..where((a) => a.id.equals('Binance'))).write(
      const AccountsCompanion(iniValue: Value(70)),
    );
    await poll();
    expect(await balance(), 70);
  });

  test('the initial value written by an old version is replaced', () async {
    SharedPreferences.setMockInitialValues({'binance_lastsync_pay': 1});
    await (db.update(db.accounts)..where((a) => a.id.equals('Binance'))).write(
      const AccountsCompanion(iniValue: Value(70)),
    );
    await poll();
    expect(await balance(), 100);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
  });

  group('with corrections of the balance', () {
    final corrections = BalanceCorrectionService.instance;

    Future<double> initialValue() async => (await (db.select(
      db.accounts,
    )..where((a) => a.id.equals('Binance'))).getSingle()).iniValue;

    test('a corrected account is not taken over by itself', () async {
      await corrections.add('Binance', 70);
      await poll();
      expect(await balance(), 70);
      expect(await BinanceBalance(db).follows('Binance'), isFalse);

      final source = await binance.createSource();
      expect(await source.syncBalance(force: true), isTrue);
      expect(await balance(), 100);
      expect(await BinanceBalance(db).follows('Binance'), isTrue);
      expect(await BinanceBalance(db).follows('bank'), isFalse);
    });

    test('asking for the one of Binance does not change the past', () async {
      final before = now.subtract(const Duration(days: 1));
      Future<double> balanceBefore() => AccountService.instance
          .getAccountsMoney(
            accountIds: ['Binance'],
            date: before,
            convertToPreferredCurrency: false,
          )
          .first;
      await addTransaction(
        't1',
        80,
        account: 'Binance',
        date: now.subtract(const Duration(days: 3)),
      );

      await (await binance.createSource()).syncBalance(force: true);
      expect(await balance(), 100);
      expect(await balanceBefore(), 80);
      expect(await initialValue(), 0);

      // An older one confirmed later is already in it
      await addTransaction(
        't2',
        -30,
        account: 'Binance',
        date: now.subtract(const Duration(days: 2)),
      );
      expect(await balance(), 100);
    });

    test('the last one is what is followed', () async {
      await poll();
      await corrections.add('Binance', 100);

      binance.spotUsdt = 150;
      await poll();

      expect(await balance(), 150);
      expect(await initialValue(), 100);
    });

    test('a movement that Binance had counted does not change it', () async {
      await poll();
      await corrections.add(
        'Binance',
        100,
        date: now.subtract(const Duration(days: 2)),
      );
      await poll();

      final sync = BinanceBalance(db);
      Future<void> add(String id, DateTime date) => sync.addMovement(
        accountIds: {'Binance'},
        date: date,
        save: () => addTransaction(id, -30, account: 'Binance', date: date),
      );
      await add('older', now.subtract(const Duration(days: 3)));
      await add('newer', now.subtract(const Duration(days: 1)));

      expect(await balance(), 100);
      final correction = (await corrections.watch(['Binance']).first).single;
      expect(correction.balance, 130);
    });
  });

  group('the balance written by an old version, not read again yet', () {
    // It has everything that it had seen until an hour ago
    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'binance_lastsync_pay': now
            .subtract(const Duration(hours: 1))
            .millisecondsSinceEpoch,
      });
      await (db.update(db.accounts)..where((a) => a.id.equals('Binance')))
          .write(const AccountsCompanion(iniValue: Value(70)));
    });

    test('is not changed by what was seen then', () async {
      final date = now.subtract(const Duration(days: 2));
      await BinanceBalance(db).addMovement(
        accountIds: {'Binance'},
        date: date,
        save: () => addTransaction('old', -30, account: 'Binance', date: date),
      );
      expect(await balance(), 70);

      await poll();
      expect(await balance(), 100);
    });

    test('is still followed after something written by hand', () async {
      FakeListener();
      addTearDown(AutoImportController.instance.dispose);
      await AutoImportController.instance.start();
      await addTransaction('hand', -5, account: 'Binance');
      await poll();
      expect(await balance(), 100);
    });
  });

  // Binance Pay never left a cursor: that version was reading Binance, and it
  // is told apart by what it always left in the preferences
  group('an old version that left no cursor', () {
    Future<void> turnOn(String? value) async {
      for (final key in [
        SettingKey.autoImportEnabled,
        SettingKey.binanceApiEnabled,
      ]) {
        await UserSettingService.instance.setItem(
          key,
          value,
          updateGlobalState: true,
        );
      }
    }

    Future<void> writeValue(double value) =>
        (db.update(db.accounts)..where((a) => a.id.equals('Binance'))).write(
          AccountsCompanion(iniValue: Value(value)),
        );

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'migration_invert_exchange_rates_v1': true,
      });
      await db.delete(db.pendingImports).go();
      await turnOn('1');
    });
    tearDown(() => turnOn(null));

    test(
      'keeps following the balance and does not take off what it had',
      () async {
        // What it wrote after a payment of 10
        await writeValue(90);
        binance.spotUsdt = 90;
        binance.pay.add({
          'orderType': 'PAY',
          'transactionId': 'P-1',
          'transactionTime': now
              .subtract(const Duration(days: 2))
              .millisecondsSinceEpoch,
          'amount': '-10',
          'currency': 'USDT',
        });
        // Without a key, the app starts without reading Binance
        FlutterSecureStorage.setMockInitialValues({});
        FakeListener();
        addTearDown(AutoImportController.instance.dispose);
        await AutoImportController.instance.start();

        final source = await binance.createSource();
        source.onEvent = catchUpCapture().handleEvent;
        expect(await source.poll(), isNull);
        final pending = (await db.select(db.pendingImports).get()).single;
        await saveImported(
          pending,
          importedTransaction(
            type: TransactionType.expense,
            accountId: 'Binance',
            amount: pending.amount,
            date: pending.date,
            categoryId: 'category',
          ),
        );
        expect(await balance(), 90);

        binance.spotUsdt = 70;
        await poll();
        expect(await balance(), 70);
      },
    );

    test('that was not reading Binance leaves the value of the user', () async {
      await turnOn('0');
      await writeValue(70);
      await BinanceBalance(db).adoptOldBalance();
      await poll();
      expect(await balance(), 70);
    });

    test(
      'is only looked at once: what is written later is of the user',
      () async {
        await (db.delete(
          db.accounts,
        )..where((a) => a.id.equals('Binance'))).go();
        await BinanceBalance(db).adoptOldBalance();
        await addAccount('Binance', iniValue: 50);
        await BinanceBalance(db).adoptOldBalance();
        await poll();
        expect(await balance(), 50);
      },
    );
  });

  test('movements that do not count yet are not subtracted', () async {
    await (db.delete(db.accounts)..where((a) => a.id.equals('Binance'))).go();
    await addAccount(
      'Binance',
      trackedSince: now.subtract(const Duration(days: 10)),
    );
    await poll();
    await addTransaction(
      'before tracking',
      40,
      account: 'Binance',
      date: now.subtract(const Duration(days: 20)),
    );
    await poll();
    expect(await balance(), 100);
  });

  group('an incomplete balance is never saved', () {
    setUp(() async {
      binance
        ..spotUsdt = 5
        ..fundingUsdt = 800
        ..otherAssets = {'BTC': 0.01, 'DUST': 3}
        ..prices = {'BTC': 100000};
      expect(await poll(), isNull);
      expect(await balance(), 1805);
    });

    test('without the Funding wallet', () async {
      binance.fundingError = (status: 503, code: -1001);
      expect(await poll(), isNotNull);
      expect(await balance(), 1805);
    });

    test('without a price', () async {
      binance.priceError = 503;
      expect(await poll(), isNotNull);
      expect(await balance(), 1805);
    });

    test('a key without access to Funding uses the rest', () async {
      binance.fundingError = (status: 401, code: -2015);
      expect(await poll(), isNull);
      expect(await balance(), 1005);
    });
  });

  // It saved as duplicates the movements that it dismissed by itself, without
  // showing them
  group('what the old version dismissed', () {
    Future<void> add(String ref) => addCaptured(
      account: 'Binance',
      ref: ref,
      sender: 'binance:pay',
      channel: CaptureChannel.api,
      status: TransactionProposalStatus.duplicate,
    );

    setUp(() => db.delete(db.pendingImports).go());

    test('is not left to review after updating', () async {
      SharedPreferences.setMockInitialValues({
        'migration_invert_exchange_rates_v1': true,
      });
      await add('P-1');
      await BinanceBalance(db).adoptOldBalance();
      // A possible duplicate of this version
      await add('P-2');
      await BinanceBalance(db).adoptOldBalance();

      expect(await PendingImportService.instance.countPending(), 1);
    });

    test('a restored backup of it keeps following the balance, without what it '
        'had dismissed', () async {
      // As the old version left it
      await (db.update(db.accounts)..where((a) => a.id.equals('Binance')))
          .write(const AccountsCompanion(iniValue: Value(500)));
      for (final key in [
        SettingKey.autoImportEnabled,
        SettingKey.binanceApiEnabled,
      ]) {
        await UserSettingService.instance.setItem(key, '1');
      }
      await add('P-1');
      final folder = (await getApplicationDocumentsDirectory()).path;
      final backup = File('$folder/old.db');
      if (await backup.exists()) await backup.delete();
      await db.customStatement('VACUUM INTO ?', [backup.path]);
      sqlite3.open(backup.path)
        ..execute("INSERT OR REPLACE INTO appData VALUES ('dbVersion', '29')")
        ..execute("DELETE FROM appData WHERE appDataKey = 'binanceSync'")
        ..dispose();

      selectFile(backup.path);
      expect(await BackupDatabaseService().importDatabase(), isTrue);

      expect(await PendingImportService.instance.countPending(), 0);
      binance.spotUsdt = 60;
      await poll();
      expect(await balance(), 60);
    });
  });
}
