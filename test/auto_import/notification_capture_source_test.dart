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

  test('something that always fails is given up after three days', () async {
    await p.orchestrator.clearSources();
    source = NotificationCaptureSource()..onEvent = (_) async => false;
    listener
      ..add('old', age: const Duration(days: 4))
      ..add('new');
    await source.start();

    expect(listener.queue.map((e) => e['content']), ['new']);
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
