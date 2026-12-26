import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/settings/pages/reminders_settings.page.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/services/notifications/reminders_service.dart';

import '../../auto_import/support/fake_listener.dart';
import '../../support/app_database.dart';
import '../../support/reminders_plugin.dart';
import '../../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  const permissions = MethodChannel('flutter.baseflow.com/permissions/methods');
  late FakeReminderPlugin plugin;
  late bool isGranted;
  var requests = 0;

  setUp(() async {
    plugin = FakeReminderPlugin()..install();
    FakeListener();
    isGranted = true;
    requests = 0;

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(permissions, (call) async {
      if (call.method != 'requestPermissions') return 1;
      requests++;
      return {for (final id in call.arguments as List) id: isGranted ? 1 : 0};
    });
    addTearDown(() => messenger.setMockMethodCallHandler(permissions, null));

    for (final key in [
      SettingKey.pendingReminders,
      SettingKey.reviewReminder,
      SettingKey.remindersTime,
    ]) {
      await UserSettingService.instance.setItem(key, null);
    }
    await addAccount('account');
    await addTransaction(
      'gas',
      -10,
      account: 'account',
      date: DateTime.now().add(const Duration(days: 3)),
      status: TransactionStatus.pending,
    );
  });

  tearDown(RemindersService.instance.dispose);

  Future<void> open(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(wrapWithApp(const RemindersSettingsPage()));
    await settle(tester);
  }

  Finder payments() => find.widgetWithText(SwitchListTile, 'Pagos que vencen');

  bool isOn(WidgetTester tester) =>
      tester.widget<SwitchListTile>(payments()).value;

  testWidgets('off, and the permission is only asked to turn one on', (
    tester,
  ) async {
    await open(tester);

    expect(isOn(tester), isFalse);
    expect(find.text('Las notificaciones están desactivadas'), findsNothing);
    expect(requests, 0);
    expect(plugin.scheduled, isEmpty);

    await tester.tap(payments());
    await settle(tester);

    expect(requests, 1);
    expect(isOn(tester), isTrue);
    expect(appStateSettings[SettingKey.pendingReminders], '1');
    expect(plugin.scheduled, hasLength(1));

    await tester.tap(payments());
    await settle(tester);

    expect(requests, 1);
    expect(isOn(tester), isFalse);
    expect(appStateSettings[SettingKey.pendingReminders], '0');
    expect(plugin.scheduled, isEmpty);
  });

  testWidgets('without permission it stays off', (tester) async {
    isGranted = false;
    plugin.areEnabled = false;
    await open(tester);

    await tester.tap(payments());
    await settle(tester);

    expect(isOn(tester), isFalse);
    expect(appStateSettings[SettingKey.pendingReminders], isNull);
    expect(plugin.scheduled, isEmpty);
    expect(find.text('Las notificaciones están desactivadas'), findsOneWidget);
  });

  testWidgets('the chosen time is saved and applied', (tester) async {
    await tester.runAsync(
      () =>
          UserSettingService.instance.setItem(SettingKey.pendingReminders, '1'),
    );
    await open(tester);
    expect(find.text('9:00'), findsOneWidget);

    // Typed, instead of moving the hands of the clock. That view of the picker
    // overflows with the font of the tests
    final onError = FlutterError.onError!;
    FlutterError.onError = (details) {
      if (!details.exceptionAsString().contains('overflowed')) onError(details);
    };
    await tester.tap(find.text('Hora del aviso'));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '7');
    await tester.enterText(find.byType(TextField).last, '45');
    await tester.tap(find.text('ACEPTAR'));
    await settle(tester);
    FlutterError.onError = onError;

    expect(find.text('7:45'), findsOneWidget);
    expect(appStateSettings[SettingKey.remindersTime], '07:45');
    final date = plugin.scheduled.values.single.date;
    expect((date.hour, date.minute), (7, 45));
  });
}
