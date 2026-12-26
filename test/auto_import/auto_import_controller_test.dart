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
import 'support/pipeline.dart' show bdvPackage;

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
      ..remove(SettingKey.binanceApiEnabled);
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
    expect(controller.state.value.listener, ListenerState.disconnected);
    expect(listener.reconnections, 1);
    expect(await amounts(), [277000]);

    listener
      ..isConnected = true
      ..add(_payment.replaceAll('277.000', '5').replaceAll('999', '111'));
    await listener.notifyApp();
    await pumpEventQueue(times: 200);
    await controller.refresh();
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

  test('Binance needs the credentials', () async {
    await controller.setSetting(SettingKey.binanceApiEnabled, true);
    await controller.setEnabled(true);
    expect(orchestrator.sources, isEmpty);
  });

  test('giving the access does not turn on the SMS that were off', () async {
    await controller.setSetting(SettingKey.smsImportEnabled, false);
    await controller.enableNotifications();
    expect(listener.smsSenders, isEmpty);
    expect(listener.packages, isNotEmpty);
  });
}
