import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/services/auto_import/capture/notification_capture_source.dart';

import 'support/fake_listener.dart';
import 'support/pipeline.dart';

const _payment =
    'Recibiste una transferencia BDV de JUAN PEREZ PRUEBA por Bs.277.000,00 '
    'bajo el número de operación 059135723999';
const _sms =
    'Recibiste un PagomovilBDV por Bs. 900,00 del 0412-0000001 '
    'Ref: 000000000003 en fecha: 14-01-25 hora: 16:40';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Pipeline p;
  late FakeListener listener;
  late NotificationCaptureSource source;

  setUp(() async {
    p = await Pipeline.create();
    listener = FakeListener();
    source = NotificationCaptureSource();
    appStateSettings.addAll({
      SettingKey.autoImportEnabled: '1',
      SettingKey.notifListenerEnabled: '1',
      SettingKey.smsImportEnabled: '1',
    });
    await p.orchestrator.registerSource(source);
  });

  test('what arrived with the app closed becomes a proposal', () async {
    listener
      ..add(_payment, title: 'Transferencia BDV recibida')
      ..add(_sms, sender: '2661', isSms: true);
    await source.start();

    final rows = await p.rows();
    expect(rows.map((r) => (r.amount, r.channel)), {
      (277000.0, CaptureChannel.notification.dbValue),
      (900.0, CaptureChannel.sms.dbValue),
    });
    expect(listener.queue, isEmpty);
  });

  test('something that is not a payment leaves the queue too', () async {
    listener.add('Tenemos una novedad para ti');
    await source.start();

    expect(await p.rows(), isEmpty);
    expect(listener.queue, isEmpty);
  });

  test('it stays in the queue until it is saved, without duplicates', () async {
    await p.db.customStatement(
      'CREATE TRIGGER fail BEFORE INSERT ON pendingImports '
      "BEGIN SELECT RAISE(ABORT, 'database is locked'); END",
    );
    listener.add(_payment, title: 'Transferencia BDV recibida');
    await source.start();
    expect(listener.queue, hasLength(1));

    await p.db.customStatement('DROP TRIGGER fail');
    // It waits before trying again
    await source.readQueue();
    expect(await p.rows(), isEmpty);

    // The app is opened again. It had been saved, but not acknowledged.
    for (var i = 0; i < 2; i++) {
      final copy = {...listener.queue.first};
      final next = NotificationCaptureSource();
      await p.orchestrator.clearSources();
      await p.orchestrator.registerSource(next);
      await next.start();
      expect(listener.queue, isEmpty);
      listener.queue.add(copy);
    }
    expect(await p.rows(), hasLength(1));
  });

  test('a movement waits as long as the database fails', () async {
    await p.db.customStatement(
      'CREATE TRIGGER fail BEFORE INSERT ON pendingImports '
      "BEGIN SELECT RAISE(ABORT, 'database is locked'); END",
    );
    listener
      ..add(_payment, age: const Duration(days: 40))
      ..add(
        'Has recibido un abono por Bs. 200,00.',
        age: const Duration(days: 40),
        failedAgo: const Duration(days: 30),
      );
    await source.start();
    expect(listener.queue, hasLength(2));
    // The first failure is the one that counts
    expect(listener.queue.first['failedAt'], isNotNull);
  });

  test('after a failure it tries again on its own', () {
    fakeAsync((async) {
      var isReady = false;
      final source = NotificationCaptureSource()
        ..onEvent = (_) async => isReady;
      listener.add(_payment);
      source.start();
      async.flushMicrotasks();
      expect(listener.queue, hasLength(1));

      isReady = true;
      async.elapse(const Duration(minutes: 5));
      expect(listener.queue, isEmpty);
      expect(async.pendingTimers, isEmpty);

      isReady = false;
      listener.add(_payment);
      source.readQueue();
      async.flushMicrotasks();
      source.stop();
      expect(async.pendingTimers, isEmpty);
    });
  });

  group('a bank that needs the AI', () {
    setUp(() {
      appStateSettings.addAll({
        SettingKey.nexusAiEnabled: '1',
        SettingKey.genericLlmParserEnabled: '1',
        SettingKey.aiParsedBanks: 'banesco_notif',
      });
    });

    void add(String text, {Duration? failedAgo}) => listener.add(
      text,
      title: 'Banesco',
      sender: banescoPackage,
      age: const Duration(days: 20),
      failedAgo: failedAgo,
    );

    test('without network, it waits and it is never lost', () async {
      const payment = 'Pago realizado por Bs. 100,00 en FARMACIA';
      add(payment);
      add(payment, failedAgo: const Duration(days: 1));
      await withFakeAi(source.start);
      expect(listener.queue, hasLength(2));
      expect(await p.rows(), isEmpty);

      // After some days, the user is asked
      listener.queue.clear();
      add(payment, failedAgo: const Duration(days: 4));
      add('Tenemos una novedad', failedAgo: const Duration(days: 4));
      await withFakeAi(source.start);
      expect(listener.queue, isEmpty);
      final row = (await p.rows()).single;
      expect((row.amount, row.type, row.status), (100, 'E', 'pending'));
      expect(row.confidence, lessThan(0.5));
    });

    test('a payment that the AI cannot see is proposed anyway', () async {
      add('Compra por 20,00 USD en TIENDA. No compartas tu clave.');
      add('Con tu clave puedes pagar hasta Bs. 500,00');
      final sent = await withFakeAi(source.start);

      expect(sent, isEmpty);
      expect(listener.queue, isEmpty);
      final row = (await p.rows()).single;
      expect((row.amount, row.currencyId), (20, 'USD'));
    });

    test('what the AI reads badly is proposed anyway', () async {
      add('Pago recibido por Bs. 100,00 de JUAN PRUEBA');
      await withFakeAi(
        source.start,
        answer: {'isTransaction': true, 'amount': 7, 'type': 'income'},
      );
      expect((await p.rows()).map((r) => (r.amount, r.type)), [(100, 'I')]);
    });

    test('what is not a movement for the AI is not proposed', () async {
      add('Gana Bs. 100,00 con tu tarjeta');
      await withFakeAi(source.start, answer: {'isTransaction': false});
      expect(await p.rows(), isEmpty);
      expect(listener.queue, isEmpty);
    });
  });

  test('a code is not proposed nor saved, whatever the amount', () async {
    listener
      ..add(
        'Tu clave dinámica es 67812345 para autorizar tu PagomovilBDV '
        'por Bs. 500,00. No la compartas.',
        title: 'Clave dinámica',
      )
      ..add(
        'BDV: Tu codigo es 67812345 para pagar Bs. 500,00',
        sender: '2661',
        isSms: true,
      )
      ..add('Pago realizado por Bs. 500,00 con la clave 67812345');
    await source.start();

    expect((await p.rows()).map((r) => r.rawText), [
      'BDV\nPago realizado por Bs. 500,00 con la clave ****',
    ]);
    expect(listener.queue, isEmpty);
  });

  test('an SMS that is not known is proposed to be reviewed', () async {
    listener
      ..add(
        'Realizaste un PagomovilBDV por Bs. 900,00 al 0412-0000001 '
        'Ref: 000000000003 en fecha: 14-01-25 hora: 16:40',
        sender: '2661',
        isSms: true,
      )
      // The date does not exist
      ..add(_sms.replaceAll('14-01', '34-01'), sender: '2661', isSms: true)
      ..add('BDV te desea feliz dia', sender: '2661', isSms: true);
    await source.start();

    final rows = await p.rows();
    expect(rows.map((r) => (r.type, r.amount)), [('E', 900), ('I', 900)]);
    expect(rows.first.bankRef, '000000000003');
    expect(rows.first.date, DateTime(2025, 1, 14, 16, 40));
    expect(rows.map((r) => r.confidence), everyElement(lessThan(0.5)));
    expect(listener.queue, isEmpty);
  });

  test('many movements are told once', () async {
    final alerts = <int>[];
    p.orchestrator.onNewPendingImport = (count) async => alerts.add(count);
    for (var i = 0; i < 10; i++) {
      listener.add(_payment.replaceAll('999', '${100 + i}'));
    }
    await source.start();
    expect(alerts, [10]);

    // Nothing new, and there is something to review
    await source.readQueue();
    expect(alerts, [10]);
  });

  test('without anything to review, the notice is taken away', () async {
    final alerts = <int>[];
    p.orchestrator.onNewPendingImport = (count) async => alerts.add(count);
    listener.add('Gana premios con Bs. en tu cuenta');
    await source.start();
    expect(alerts, [0]);

    // It is still waiting
    source.onEvent = (_) async => false;
    listener.add(_payment);
    await source.readQueue();
    expect(alerts, [0]);
  });

  group('equal payments', () {
    const text = 'Pagaste Bs. 50,00 a COMERCIO PRUEBA J-301234567';

    test('the ones of other days are read together and none is lost', () async {
      listener
        ..add(text, age: const Duration(days: 5))
        ..add(text, age: const Duration(days: 2));
      await source.start();
      expect(await p.amounts(), [50, 50]);
    });

    test('the ones of a day may be the same: the user decides', () async {
      listener
        ..add('$text a las 15:20', age: const Duration(hours: 20))
        ..add('$text a las 15:20');
      await source.start();
      expect(await p.amounts(), [50]);
      expect(await p.amounts('duplicate'), [50]);
    });

    test('with the date in the text too', () async {
      const card =
          'Operacion en linea con tu Tarjeta Internacional #1234 por \$.20,00 '
          'el 06-04-26 a las 12:10.';
      listener
        ..add(card, age: const Duration(minutes: 1))
        ..add(card);
      await source.start();
      expect(await p.amounts(), [20]);
      expect(await p.amounts('duplicate'), [20]);
    });

    test('with the same reference they are one', () async {
      listener
        ..add(_payment, age: const Duration(minutes: 1))
        ..add(_payment);
      await source.start();
      expect(await p.rows(), hasLength(1));
    });

    test('the same notification is one, however late it is read', () async {
      listener.add(text, age: const Duration(days: 20));
      final copy = {...listener.queue.single};
      await source.start();
      listener.queue.add({...copy, 'id': 99});
      await source.readQueue();
      expect(await p.rows(), hasLength(1));
      expect(listener.queue, isEmpty);
    });
  });

  test('two sources that read the same queue do not repeat it', () async {
    listener
      ..add(_payment)
      ..add('Has recibido un abono por Bs. 200,00.');
    final other = NotificationCaptureSource();
    await p.orchestrator.registerSource(other);
    await Future.wait([source.start(), other.start()]);
    expect(await p.rows(), hasLength(2));
    expect(listener.queue, isEmpty);
  });

  test('what arrives while it reads is read too', () async {
    final read = <String>[];
    source.onEvent = (event) async {
      read.add(event.rawText);
      if (read.length == 1) {
        listener.add('second');
        source.readQueue().ignore();
      }
      return true;
    };
    listener.add('first');
    await source.start();

    expect(read, ['BDV\nfirst', 'BDV\nsecond']);
  });
}
