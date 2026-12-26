import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/allowed_packages.dart';

import 'support/pipeline.dart';

String _pos(String amount, String ref, String day) =>
    'Operaciones por Punto de venta / BiopagoBDV\n'
    'Pago sin contacto realizado en punto de venta por Bs. $amount, '
    'bajo el #$ref, disp. 100.000,50 el $day a las 15:20.';

String _card(String amount, String day) =>
    'Pago en linea con tu Tarjeta Internacional\n'
    'Operacion en linea con tu Tarjeta Internacional #1234 por \$.$amount '
    'el $day a las 12:10. Inf. 0500-0000000';

const _transfer =
    'Transferencia BDV recibida\n'
    'Recibiste una transferencia BDV de JUAN PEREZ PRUEBA por Bs.100,00 '
    'bajo el número de operación 010000000001';

const _deposit = 'Aviso BDV\nHas recibido un abono por Bs. 200,00.';

const _aiPayment = 'Banesco\nPago realizado por Bs. 100,00 en FARMACIA';

const _aiAnswer = {
  'isTransaction': true,
  'amount': 100,
  'currencyCode': 'VES',
  'type': 'expense',
  'bankName': 'Banesco',
  'confidence': 0.9,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Pipeline p;

  setUp(() async {
    p = await Pipeline.create();
    await p.addAccount('bdv', 'Banco de Venezuela', 'VES');
  });

  Future<void> addTransaction({
    required double value,
    required TransactionType type,
    required DateTime date,
    String account = 'bdv',
    String? to,
    double? valueInDestiny,
    String? notes,
  }) => p.db
      .into(p.db.transactions)
      .insert(
        TransactionsCompanion.insert(
          id: 'tx',
          date: date,
          accountID: account,
          value: value,
          type: type,
          isHidden: const Value(false),
          categoryID: Value(to == null ? 'C19' : null),
          receivingAccountID: Value(to),
          valueInDestiny: Value(valueInDestiny),
          notes: Value(notes),
        ),
      );

  group('references', () {
    test('two purchases with the same card are both kept', () async {
      await p.addAccount('usd', 'Banco de Venezuela USD', 'USD');
      await p.notify(_card('300,00', '06-04-26'));
      await p.notify(_card('20,00', '07-04-26'));

      expect(await p.amounts(), [300, 20]);
      expect((await p.rows()).map((r) => r.bankRef), [null, null]);
      expect((await p.rows()).map((r) => r.accountId), ['usd', 'usd']);
    });

    test('a short reference used again is another purchase', () async {
      await p.notify(_pos('4.500,00', '4321', '06-04-26'));
      await p.notify(_pos('80.000,00', '4321', '20-10-26'));
      await p.notify(_pos('120,00', '4321', '20-10-26'));

      expect(await p.amounts(), [4500, 80000, 120]);
    });

    test('the same purchase is kept once, whatever the text around', () async {
      for (var i = 0; i < 2; i++) {
        await p.notify(_pos('80.000,00', '4321', '06-04-26'));
        await p.notify(_pos('4.500,00', '4321', '06-04-26'));
        await p.notify('${_pos('4.500,00', '4321', '06-04-26')} ');
      }
      expect(await p.rows(), hasLength(2));
    });

    test('a short reference at another time is a possible duplicate', () async {
      final morning = _pos('500,00', '4321', '06-04-26');
      final evening = morning.replaceFirst(RegExp(r'\d{2}:\d{2}'), '18:45');
      expect(evening, isNot(morning));

      for (var i = 0; i < 2; i++) {
        await p.notify(morning);
        await p.notify(evening);
      }
      expect(await p.amounts(), [500]);
      expect(await p.amounts('duplicate'), [500]);
    });

    test(
      'a long reference in another account is a possible duplicate',
      () async {
        String transfer(String body) =>
            'Transferencia BDV recibida\n'
            'Recibiste una transferencia por Bs. 500,00 $body Ref: 123456789012';
        await p.notify(transfer('hoy'));
        await (p.db.update(p.db.accounts)..where((a) => a.id.equals('bdv')))
            .write(AccountsCompanion(closingDate: Value(DateTime.now())));
        await p.addAccount('new', 'Banco de Venezuela 2', 'VES');
        await p.notify(transfer('ahora'));

        expect((await p.rows()).map((r) => (r.accountId, r.status)), [
          ('bdv', 'pending'),
          ('new', 'duplicate'),
        ]);
      },
    );

    test('a reference that only shares its first digits is another', () async {
      await addTransaction(
        value: -4500,
        type: TransactionType.expense,
        date: DateTime(2026, 4, 6, 15, 20),
        notes: '[auto:notification:bdv] ref=#4321',
      );

      await p.notify(_pos('4.500,00', '43', '06-04-26'));
      expect(await p.amounts(), [4500]);

      await p.notify(_pos('4.500,00', '4321', '06-04-26'));
      expect(await p.rows(), hasLength(1));
    });

    test('the SMS and the notification of a payment are not two', () async {
      const payment =
          'Recibiste un PagomovilBDV por Bs.11.000,00 del 0412-0000001';
      const date = 'en fecha: 10-03-26 hora: 08:15.';

      await p.sms('$payment Ref: 100000000001 $date');
      await p.notify(
        'PagomovilBDV recibido\n'
        '$payment bajo el número de operación 010000000002 $date',
      );

      expect(await p.amounts(), [11000]);
      // The user can still say that it is another one
      expect(await p.amounts('duplicate'), [11000]);
    });
  });

  group('movements without a reference', () {
    test(
      'equal payments are never dropped, but only one is proposed',
      () async {
        final noon = DateTime(2026, 5, 10, 12);
        await p.notify(_deposit, id: '1', postTime: 1, at: noon);
        await p.notify(
          _deposit,
          id: '2',
          postTime: 2,
          at: noon.add(const Duration(hours: 1)),
        );
        expect(await p.amounts(), [200]);
        expect(await p.amounts('duplicate'), [200]);

        await p.notify(
          _deposit,
          id: '3',
          postTime: 3,
          at: noon.add(const Duration(days: 1)),
        );
        expect(await p.amounts(), [200, 200]);
      },
    );

    test('the same notification posted again is dropped', () async {
      await p.notify(_deposit, id: '1', postTime: 1);
      await p.notify(_deposit, id: '1', postTime: 1);
      expect(await p.rows(), hasLength(1));
    });

    test('the same event delivered again is dropped', () async {
      final at = DateTime(2026, 5, 10, 12);
      await p.notify(_deposit, at: at);
      await p.notify(_deposit, at: at);
      expect(await p.rows(), hasLength(1));
    });

    test('a transaction written by hand has to go the same way', () async {
      final noon = DateTime(2026, 5, 10, 12);
      await addTransaction(
        value: -200,
        type: TransactionType.expense,
        date: noon,
      );
      await p.notify(_deposit, at: noon);
      expect(await p.amounts(), [200]);
    });

    test('a transaction written by hand is a possible duplicate', () async {
      final noon = DateTime(2026, 5, 10, 12);
      await addTransaction(
        value: 200,
        type: TransactionType.income,
        date: noon,
      );
      await p.notify(_deposit, at: noon.add(const Duration(hours: 1)));
      expect(await p.amounts('duplicate'), [200]);
    });

    test('without account, the same amount is a possible duplicate', () async {
      final noon = DateTime(2026, 5, 10, 12);
      await p.db.delete(p.db.accounts).go();
      await p.notify(_deposit, at: noon);
      await p.notify(_deposit, at: noon.add(const Duration(hours: 1)));
      expect(await p.amounts(), [200]);
      expect(await p.amounts('duplicate'), [200]);
    });
  });

  group('Binance', () {
    final noon = DateTime(2026, 5, 10, 12);

    setUp(() => p.addAccount('binance', 'Binance', 'USD'));

    Future<void> p2p(String type, String amount, [String order = '1']) =>
        p.binance('binance:c2c_p2p', {
          'orderNumber': order,
          'tradeType': type,
          'asset': 'USDT',
          'amount': amount,
          'orderStatus': 'COMPLETED',
          'createTime': noon
              .add(const Duration(hours: 3))
              .millisecondsSinceEpoch,
        });

    test('a sale is not the deposit of the same amount', () async {
      await addTransaction(
        account: 'binance',
        value: 100,
        type: TransactionType.income,
        date: noon,
      );
      await p2p('SELL', '100');
      expect(await p.amounts(), [100]);
    });

    test('a sale is not an incoming transfer', () async {
      await addTransaction(
        value: 24000,
        type: TransactionType.transfer,
        to: 'binance',
        valueInDestiny: 50,
        date: noon,
      );
      await p2p('SELL', '50.60');
      expect(await p.amounts(), [50.6]);
    });

    test('two sales of the same amount are both proposed', () async {
      await addTransaction(
        account: 'binance',
        value: -100,
        type: TransactionType.expense,
        date: noon,
        notes: '[auto:api:binance] ref=1',
      );
      await p2p('SELL', '100', '1');
      expect(await p.rows(), isEmpty);
      await p2p('SELL', '100', '2');
      expect(await p.amounts(), [100]);
    });

    test('an order is the same one in another account', () async {
      await p2p('SELL', '100', '123456789');
      final saved = (await p.rows()).single;
      await (p.db.update(p.db.accounts)..where((a) => a.id.equals('binance')))
          .write(AccountsCompanion(closingDate: Value(noon)));
      await p.addAccount('new', 'Binance 2', 'USD');
      await p2p('SELL', '100', '123456789');
      expect((await p.rows()).map((r) => r.id), [saved.id]);

      // Also when only the transaction is left
      await p.db.delete(p.db.pendingImports).go();
      await addTransaction(
        account: 'binance',
        value: -100,
        type: TransactionType.expense,
        date: noon,
        notes: '[auto:api:binance] ref=123456789',
      );
      await p2p('SELL', '100', '123456789');
      expect(await p.rows(), isEmpty);
    });

    test('what the user already wrote is a possible duplicate', () async {
      for (final (type, value, from, to, received) in [
        ('SELL', -100.0, 'binance', null, null),
        ('SELL', 100.0, 'binance', 'bdv', 48000.0),
        ('BUY', 48000.0, 'bdv', 'binance', 100.0),
        // With a small fee
        ('BUY', 48000.0, 'bdv', 'binance', 99.5),
      ]) {
        await p.db.delete(p.db.transactions).go();
        await p.db.delete(p.db.pendingImports).go();
        await addTransaction(
          account: from,
          value: value,
          type: to != null ? TransactionType.transfer : TransactionType.expense,
          to: to,
          valueInDestiny: received,
          date: noon,
        );
        await p2p(type, '100');
        expect(await p.amounts(), isEmpty, reason: '$type $value');
        expect(await p.amounts('duplicate'), [100], reason: '$type $value');
      }
    });
  });

  group('accounts', () {
    Future<List<String>> names() async => [
      for (final a in await p.db.select(p.db.accounts).get()) a.name,
    ];

    setUp(() => p.db.delete(p.db.accounts).go());

    test('they are never created', () async {
      await p.addAccount('mine', 'BDV', 'VES');
      await p.addAccount('usd', 'Banco de Venezuela', 'USD');
      expect(await p.notify(_transfer), isTrue);

      expect((await p.rows()).single.accountId, isNull);
      expect(await names(), ['BDV', 'Banco de Venezuela']);
    });

    test('a similar name is enough if there is only one', () async {
      await p.addAccount('payroll', 'Banco de Venezuela Nomina', 'VES');
      await p.notify(_transfer);
      expect((await p.rows()).single.accountId, 'payroll');

      await p.db.delete(p.db.pendingImports).go();
      await p.addAccount('other', 'Banco de Venezuela Ahorro', 'VES');
      await p.notify('$_transfer.');
      expect((await p.rows()).single.accountId, isNull);
    });

    test('a closed one is not used', () async {
      await p.addAccount(
        'closed',
        'Banco de Venezuela',
        'VES',
        closingDate: DateTime(2026, 2),
      );
      await p.notify(_transfer);
      expect((await p.rows()).single.accountId, isNull);
    });
  });

  group('events that could not be saved', () {
    test('they are read when they are delivered again', () async {
      await p.db.customStatement(
        'CREATE TRIGGER fail BEFORE INSERT ON pendingImports '
        "BEGIN SELECT RAISE(ABORT, 'database is locked'); END",
      );
      expect(await p.notify(_transfer, id: '1', postTime: 1), isFalse);
      expect(await p.rows(), isEmpty);

      await p.db.customStatement('DROP TRIGGER fail');
      expect(await p.notify(_transfer, id: '1', postTime: 1), isTrue);
      expect(await p.rows(), hasLength(1));
    });

    test('events at the same time see each other', () async {
      await Future.wait([
        for (var i = 0; i < 5; i++) p.notify('$_transfer${' ' * i}'),
      ]);
      expect(await p.rows(), hasLength(1));
    });
  });

  group('AI', () {
    void turnOn({String ai = '1', String? parser = '1', String? banks}) =>
        appStateSettings.addAll({
          SettingKey.autoImportEnabled: '1',
          SettingKey.notifListenerEnabled: '1',
          SettingKey.nexusAiEnabled: ai,
          SettingKey.genericLlmParserEnabled: parser,
          SettingKey.aiParsedBanks: banks,
        });

    test('nothing is sent unless the user has turned everything on', () async {
      for (final (ai, parser, banks) in [
        ('0', '1', 'banesco_notif'),
        ('1', '0', 'banesco_notif'),
        ('1', null, 'banesco_notif'),
        ('1', '1', null),
        ('1', '1', 'mercantil_notif'),
      ]) {
        turnOn(ai: ai, parser: parser, banks: banks);
        final sent = await withFakeAi(() async {
          expect(await p.notify(_aiPayment, sender: banescoPackage), isTrue);
        }, answer: _aiAnswer);
        expect(sent, isEmpty, reason: '$ai $parser $banks');
        expect(allowedNotificationPackages(), isNot(contains(banescoPackage)));
      }
    });

    test('a bank without a parser is read if the user turned it on', () async {
      turnOn(banks: 'banesco_notif,mercantil_notif');
      final sent = await withFakeAi(
        () => p.notify(_aiPayment, sender: banescoPackage),
        answer: _aiAnswer,
      );
      expect(sent, hasLength(1));
      expect(await p.amounts(), [100]);
      expect(allowedNotificationPackages(), contains(banescoPackage));
      expect(allowedNotificationPackages(), contains(bdvPackage));
    });

    test('a bank that the user turned off is not listened to', () {
      turnOn(ai: '0');
      expect(allowedNotificationPackages(), contains(bdvPackage));
      appStateSettings[SettingKey.bdvNotifProfileEnabled] = '0';
      expect(allowedNotificationPackages(), isEmpty);
    });

    test('codes are never sent', () async {
      turnOn(banks: 'banesco_notif');
      final sent = await withFakeAi(() async {
        await p.notify(
          'BDV\nLa clave de pago para procesar tu operacion es 11111111',
        );
        await p.notify(
          'Banesco\nTu codigo para pagar Bs. 100,00 es 123456',
          sender: banescoPackage,
        );
      }, answer: _aiAnswer);
      expect(sent, isEmpty);
    });

    test('what a parser understood is not sent', () async {
      turnOn();
      final sent = await withFakeAi(() async {
        await p.notify(_transfer);
        await p.notify('$_transfer.');
        await p.notify('BDV\nTu pago por Bs. 5,00 fue rechazado');
        await p.notify('BDV\nTu saldo disponible es Bs. 5,00');
      }, answer: _aiAnswer);
      expect(sent, isEmpty);
      expect(await p.rows(), hasLength(1));
    });

    test('without an answer, the event is read again later', () async {
      turnOn(banks: 'banesco_notif');
      await withFakeAi(() async {
        expect(await p.notify(_aiPayment, sender: banescoPackage), isFalse);
      });
      await withFakeAi(() async {
        expect(await p.notify(_aiPayment, sender: banescoPackage), isTrue);
      }, answer: _aiAnswer);
      expect(await p.amounts(), [100]);
    });
  });
}
