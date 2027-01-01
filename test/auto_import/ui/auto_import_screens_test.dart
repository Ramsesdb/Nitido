import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/auth/returning_user_flow.dart';
import 'package:nitido/app/onboarding/slides/s08_activate_listener.dart';
import 'package:nitido/app/onboarding/slides/s09_apps_included.dart';
import 'package:nitido/app/onboarding/slides/s11_ready.dart';
import 'package:nitido/app/settings/pages/auto_import/auto_import_settings.page.dart';
import 'package:nitido/app/settings/pages/auto_import/capture_diagnostics.page.dart';
import 'package:nitido/app/settings/pages/auto_import/capture_permissions.page.dart';
import 'package:nitido/app/settings/widgets/settings_quick_access.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';

import '../support/fake_listener.dart';
import '../support/review_app.dart';

void main() {
  useReviewApp();

  final controller = AutoImportController.instance;
  final sources = CaptureOrchestrator.instance;
  late FakeListener listener;

  setUp(() async {
    for (final key in [
      SettingKey.autoImportEnabled,
      SettingKey.notifListenerEnabled,
      SettingKey.smsImportEnabled,
      SettingKey.genericLlmParserEnabled,
      SettingKey.aiParsedBanks,
      SettingKey.nexusAiEnabled,
    ]) {
      await UserSettingService.instance.setItem(key, null);
    }
    listener = FakeListener();

    // The phone does not have the apps of any bank
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in ['installed_apps', 'com.nitido.capture/quirks']) {
      messenger.setMockMethodCallHandler(
        MethodChannel(name),
        (call) async => switch (call.method) {
          'getInstalledApps' => <Object?>[],
          'isRestrictedSettingsAllowed' => true,
          _ => null,
        },
      );
    }
  });
  tearDown(() async {
    controller.dispose();
    await sources.clearSources();
  });

  /// The slides are taller than the tests, and their fonts are not here.
  Future<void> open(WidgetTester tester, Widget page) async {
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      if (!'$details'.contains('overflowed')) original?.call(details);
    };
    addTearDown(() => FlutterError.onError = original);
    await openPages(tester, [Scaffold(body: page)]);
  }

  bool shows(String text) => find.textContaining(text).evaluate().isNotEmpty;
  bool? switchOf(WidgetTester tester, String text) => tester
      .widget<SwitchListTile>(find.widgetWithText(SwitchListTile, text))
      .value;

  testWidgets('the quick access starts and stops the capture now', (
    tester,
  ) async {
    await onDb(tester, controller.enableNotifications);
    await open(tester, const SettingsQuickAccess());
    final before = (sources.sources.length, listener.packages.isNotEmpty);

    await tester.tap(find.byType(Switch).last);
    await settle(tester);
    final after = (sources.sources.length, listener.packages.isNotEmpty);
    await closeApp(tester);

    expect((before, after), ((1, true), (0, false)));
    expect(appStateSettings[SettingKey.autoImportEnabled], '0');
  });

  testWidgets('the onboarding turns on what it sells', (tester) async {
    var isDone = false;
    await open(tester, Slide08ActivateListener(onNext: () => isDone = true));
    await tester.tap(find.text('Siguiente'));
    await settle(tester);
    await open(tester, Slide11Ready(onFinish: () {}, isFinishing: false));
    final isTold = shows('ready to confirm');
    await closeApp(tester);

    expect((isDone, isTold), (true, true));
    expect(controller.isEnabled, isTrue);
    expect(sources.sources, hasLength(1));
    expect(listener.packages, isNotEmpty);
  });

  testWidgets('without the access nothing is turned on', (tester) async {
    listener.isGranted = false;
    var isDone = false;
    await open(tester, Slide08ActivateListener(onNext: () => isDone = true));
    await tester.tap(find.text('Omitir'));
    await settle(tester);
    await open(tester, Slide11Ready(onFinish: () {}, isFinishing: false));
    final isTold = shows('is off');
    await closeApp(tester);

    expect((isDone, isTold), (true, true));
    expect(sources.sources, isEmpty);
    expect(listener.packages, isEmpty);
  });

  testWidgets('the onboarding does not promise the banks that need the AI', (
    tester,
  ) async {
    await onDb(tester, controller.enableNotifications);
    await open(tester, Slide09AppsIncluded(onNext: () {}, onSkip: () {}));
    final hasBadge = shows('NEEDS AI');
    final ownParser = listener.packages.length;

    final tile = find.ancestor(
      of: find.text('Banesco'),
      matching: find.byType(Row),
    );
    await tester.ensureVisible(find.text('Banesco'));
    await settle(tester, 2);
    await tester.tap(
      find
          .descendant(of: tile.first, matching: find.byType(GestureDetector))
          .first,
    );
    await settle(tester);
    await closeApp(tester);

    expect(hasBadge, isTrue);
    expect(UserSettingService.instance.aiParsedBanks, ['banesco_notif']);
    // Nothing more is read until the AI is on
    expect(listener.packages, hasLength(ownParser));
  });

  testWidgets('a returning user keeps the choice of the other phone', (
    tester,
  ) async {
    Future<bool> enter(String? synced) async {
      await onDb(tester, () async {
        await UserSettingService.instance.setItem(
          SettingKey.autoImportEnabled,
          synced,
        );
        await UserSettingService.instance.setItem(
          SettingKey.notifListenerEnabled,
          null,
        );
        await AppDataService.instance.setItem(AppDataKey.introSeen, null);
      });
      await open(tester, const ReturningUserFlow(displayName: 'x'));
      await tester.tap(find.text('Continuar'));
      // The last thing that it saves, once the capture is on or stays off
      for (
        var i = 0;
        i < 200 && appStateData[AppDataKey.introSeen] != '1';
        i++
      ) {
        await settle(tester, 1);
      }
      expect(appStateData[AppDataKey.introSeen], '1');
      final result = controller.isEnabled;
      await closeApp(tester);
      return result;
    }

    final results = [await enter('0'), await enter(null)];
    expect(results, [false, true]);
  });

  testWidgets('the settings tell what is happening', (tester) async {
    listener.isGranted = false;
    await onDb(tester, controller.enableNotifications);
    await open(tester, const AutoImportSettingsPage());
    final isWarned = shows('Nitido cannot read');
    final hasSms = switchOf(tester, 'Bank SMS');

    listener.isGranted = true;
    await onDb(tester, controller.refresh);
    await settle(tester, 2);
    final isConnected = shows('Nitido receives');

    await tester.tap(find.widgetWithText(SwitchListTile, 'Bank SMS'));
    await settle(tester);
    final senders = listener.smsSenders;
    await closeApp(tester);

    expect((isWarned, hasSms, isConnected), (true, true, true));
    expect(senders, isEmpty);
    expect(listener.packages, isNotEmpty);
  });

  testWidgets('the other pages open', (tester) async {
    await onDb(tester, controller.enableNotifications);
    await open(tester, const CapturePermissionsPage());
    final hasAccess = shows('notif') || shows('Notif');
    await open(tester, const CaptureDiagnosticsPage());
    final hasStatus = shows('Nitido receives');
    await closeApp(tester);
    expect((hasAccess, hasStatus), (true, true));
  });
}
