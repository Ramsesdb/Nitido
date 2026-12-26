import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/auto_import/capture/binance_api_capture_source.dart';
import 'package:nitido/core/services/auto_import/capture/notification_capture_source.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';

import '../support/app_database.dart';
import 'support/fake_listener.dart';
import 'support/pipeline.dart' show banescoPackage, bdvPackage, withFakeAi;

const _payment =
    'Recibiste una transferencia BDV de JUAN PEREZ PRUEBA por Bs.277.000,00 '
    'bajo el número de operación 059135723999';

void main() {
  useAppDatabase();

  final controller = AutoImportController.instance;
  final orchestrator = CaptureOrchestrator.instance;
  late FakeListener listener;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    await db.delete(db.pendingImports).go();
    appStateSettings
      ..remove(SettingKey.autoImportEnabled)
      ..remove(SettingKey.notifListenerEnabled)
      ..remove(SettingKey.smsImportEnabled)
      ..remove(SettingKey.binanceApiEnabled)
      ..remove(SettingKey.binanceApiProfileEnabled)
      ..remove(SettingKey.nexusAiEnabled)
      ..remove(SettingKey.genericLlmParserEnabled)
      ..remove(SettingKey.aiParsedBanks);
    listener = FakeListener();
  });

  tearDown(() async {
    controller.dispose();
    await orchestrator.clearSources();
  });

  Future<List<double>> amounts() async => [
    for (final row in await db.select(db.pendingImports).get()) row.amount,
  ];

  test('without the user nothing is read', () async {
    listener.add(_payment);
    await controller.start();

    expect(orchestrator.sources, isEmpty);
    expect(listener.packages, isEmpty);
    expect(listener.smsSenders, isEmpty);
    expect(listener.queue, isEmpty);
    expect(controller.state.value.listener, ListenerState.off);
  });

  test('it starts as soon as the access is given, without a restart', () async {
    listener
      ..isGranted = false
      ..isConnected = false;
    await controller.start();
    await controller.enableNotifications();
    expect(controller.state.value.listener, ListenerState.noPermission);

    // The user comes back from the settings of Android
    listener
      ..isGranted = true
      ..add(_payment, title: 'Transferencia BDV recibida');
    await controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await orchestrator.readNotifications();
    expect(controller.state.value.listener, ListenerState.disconnected);
    expect(listener.reconnections, 1);
    expect(await amounts(), [277000]);

    listener
      ..isConnected = true
      ..add(_payment.replaceAll('277.000', '5').replaceAll('999', '111'));
    await listener.notifyApp();
    await pumpEventQueue(times: 200);
    await controller.refresh();
    await orchestrator.readNotifications();
    expect(controller.state.value.listener, ListenerState.connected);
    expect(await amounts(), [277000, 5]);
    expect(orchestrator.sources, hasLength(1));
  });

  test('turning it off stops everything now', () async {
    await BinanceCredentialsStore.instance.save(
      apiKey: 'fake_key',
      apiSecret: 'fake_secret',
    );
    await controller.setSetting(SettingKey.binanceApiEnabled, true);
    await controller.enableNotifications();
    expect(orchestrator.sources, [
      isA<NotificationCaptureSource>(),
      isA<BinanceApiCaptureSource>(),
    ]);
    expect(listener.packages, contains(bdvPackage));
    expect(listener.smsSenders, contains('2661'));

    // Only the notifications
    await controller.setSetting(SettingKey.notifListenerEnabled, false);
    expect(listener.packages, isEmpty);
    expect(listener.smsSenders, isNotEmpty);
    await controller.setSetting(SettingKey.smsImportEnabled, false);
    expect(listener.smsSenders, isEmpty);
    expect(orchestrator.sources, [isA<BinanceApiCaptureSource>()]);

    await controller.setSetting(SettingKey.notifListenerEnabled, true);
    await controller.setEnabled(false);
    expect(orchestrator.sources, isEmpty);
    expect(listener.packages, isEmpty);
    expect(controller.state.value.listener, ListenerState.off);
  });

  test('turning it off stops what the AI had left to read', () async {
    FlutterSecureStorage.setMockInitialValues({
      'ai_credentials_nexus': jsonEncode({'apiKey': 'k'}),
    });
    appStateSettings.addAll({
      SettingKey.autoImportEnabled: '1',
      SettingKey.notifListenerEnabled: '1',
      SettingKey.nexusAiEnabled: '1',
      SettingKey.genericLlmParserEnabled: '1',
      SettingKey.aiParsedBanks: 'banesco_notif',
    });
    for (var i = 0; i < 6; i++) {
      listener.add(
        'Pago realizado por Bs. 10$i,00 en FARMACIA',
        title: 'Banesco',
        sender: banescoPackage,
      );
    }

    final sent = await withFakeAi(
      () async {
        await controller.refresh();
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(listener.packages, contains(banescoPackage));

        // It does not wait for the answer of the AI
        final watch = Stopwatch()..start();
        await controller.setEnabled(false);
        expect(watch.elapsedMilliseconds, lessThan(400));
        expect(listener.packages, isEmpty);
        expect(listener.queue, isEmpty);
        expect(controller.state.value.listener, ListenerState.off);

        await Future<void>.delayed(const Duration(seconds: 2));
      },
      answer: {'isTransaction': false},
      delay: const Duration(milliseconds: 500),
    );
    expect(sent, hasLength(1));
  });

  test('Binance needs the credentials and its profile', () async {
    await controller.setSetting(SettingKey.binanceApiEnabled, true);
    await controller.setEnabled(true);
    expect(orchestrator.sources, isEmpty);

    await BinanceCredentialsStore.instance.save(
      apiKey: 'fake_key',
      apiSecret: 'fake_secret',
    );
    await controller.setSetting(SettingKey.binanceApiProfileEnabled, false);
    expect(orchestrator.sources, isEmpty);
    expect((await orchestrator.pollNow()).isActive, isFalse);

    await controller.setSetting(SettingKey.binanceApiProfileEnabled, true);
    expect(orchestrator.sources, [isA<BinanceApiCaptureSource>()]);
  });

  test(
    'a new key of Binance does not wait for the errors of the old',
    () async {
      await BinanceCredentialsStore.instance.save(
        apiKey: 'fake_key',
        apiSecret: 'fake_secret',
      );
      await controller.setSetting(SettingKey.binanceApiEnabled, true);
      await controller.setEnabled(true);
      final old = orchestrator.sources.single;

      await controller.refresh();
      expect(orchestrator.sources, [same(old)]);
      await controller.refresh(isNewBinanceKey: true);
      expect(orchestrator.sources, [isNot(same(old))]);
    },
  );

  test('giving the access does not turn on the SMS that were off', () async {
    await controller.setSetting(SettingKey.smsImportEnabled, false);
    await controller.enableNotifications();
    expect(listener.smsSenders, isEmpty);
    expect(listener.packages, isNotEmpty);
  });
}
