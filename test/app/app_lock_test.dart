import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:nitido/app/auth/app_lock_gate.dart';
import 'package:nitido/app/auth/biometric_lock_screen.dart';
import 'package:nitido/app/settings/pages/app_lock_settings.page.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/shared/key_value_service.dart';
import 'package:nitido/core/database/services/user-setting/app_lock_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:nitido/main.dart';

import '../support/app_database.dart';
import '../support/fake_local_auth.dart';
import '../support/fonts.dart';

void main() {
  useAppDatabase();

  final service = AppLockService.instance;
  late FakeLocalAuth auth;
  late DateTime clock;

  setUp(() async {
    await AppDataService.instance.initializeGlobalStateMap();
    skipFontsDownload();
    LocalAuthPlatform.instance = auth = FakeLocalAuth();
    clock = DateTime(2026);
    service.now = () => clock;
    service.isLocked.value = false;
    appStateSettings[SettingKey.font] = '0';
    appStateData[AppDataKey.onboarded] = '1';
    appStateData[AppDataKey.introSeen] = '0'; // The dashboard is not needed
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  void goTo(WidgetTester tester, List<AppLifecycleState> states) =>
      states.forEach(tester.binding.handleAppLifecycleStateChanged);

  void leave(WidgetTester tester) => goTo(tester, [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]);

  void comeBack(WidgetTester tester) => goTo(tester, [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]);

  final lockScreen = find.byType(BiometricLockScreen);

  /// Runs the real app. Some decorations of the desktop do not work in the
  /// tests: those errors are ignored.
  Future<void> withApp(WidgetTester tester, Future<void> Function() run) async {
    final onError = FlutterError.onError;
    FlutterError.onError = (_) {};
    try {
      await tester.pumpWidget(InitializeApp(key: appStateKey));
      await settle(tester);
      await run();
      await tester.pumpWidget(const SizedBox());
      await settle(tester);
    } finally {
      FlutterError.onError = onError;
    }
  }

  /// A page with something half written, under the lock.
  Future<void> pumpGate(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => AppLockGate(child: child!),
      home: const Scaffold(body: TextField()),
    ),
  );

  testWidgets('it asks when the app starts, and again after a while in the '
      'background, keeping the open screens', (tester) async {
    appStateSettings[SettingKey.biometricEnabled] = '1';

    await withApp(tester, () async {
      final app = tester.element(
        find.byType(NitidoAppEntryPoint, skipOffstage: false),
      );
      final promptsAtStart = auth.prompts;
      final isOpen = lockScreen.evaluate().isEmpty;

      leave(tester);
      clock = clock.add(const Duration(seconds: 29));
      comeBack(tester);
      await settle(tester);
      final promptsAfterShortWhile = auth.prompts;

      auth.answer = false;
      leave(tester);
      clock = clock.add(const Duration(seconds: 30));
      comeBack(tester);
      await settle(tester);

      expect((promptsAtStart, isOpen), (1, true));
      expect(promptsAfterShortWhile, 1);
      expect(auth.prompts, 2);
      expect(lockScreen, findsOneWidget);
      expect(app.mounted, isTrue);
    });
  });

  testWidgets('enabling it with the app open keeps the open screens', (
    tester,
  ) async {
    appStateSettings[SettingKey.biometricEnabled] = '0';
    onGlobalAppStateRefresh = () => appStateKey.currentState?.refreshAppState();
    addTearDown(() => onGlobalAppStateRefresh = null);

    await withApp(tester, () async {
      final app = tester.element(
        find.byType(NitidoAppEntryPoint, skipOffstage: false),
      );
      await tester.runAsync(
        () => UserSettingService.instance.setItem(
          SettingKey.biometricEnabled,
          '1',
          updateGlobalState: true,
        ),
      );
      await settle(tester);

      expect(app.mounted, isTrue);
      expect(lockScreen, findsNothing);
    });
  });

  testWidgets('the back button does nothing while the app is locked', (
    tester,
  ) async {
    appStateSettings[SettingKey.biometricEnabled] = '1';
    auth.answer = false;

    await withApp(tester, () async {
      final observer =
          tester.state<State>(find.byType(InitializeApp))
              as WidgetsBindingObserver;
      expect(await observer.didPopRoute(), isTrue);
      service.isLocked.value = false;
      expect(await observer.didPopRoute(), isFalse);
    });
  });

  /// The back gesture of Android 14, that the pages can take for themselves.
  Future<void> backGesture(WidgetTester tester) async {
    for (final (method, arguments) in [
      (
        'startBackGesture',
        {
          'touchOffset': [5.0, 300.0],
          'progress': 0.0,
          'swipeEdge': 0,
        },
      ),
      ('commitBackGesture', null),
    ]) {
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.backGesture.name,
        SystemChannels.backGesture.codec.encodeMethodCall(
          MethodCall(method, arguments),
        ),
        (_) {},
      );
      await tester.pump();
    }
    await settle(tester);
  }

  testWidgets('the back gesture does not close the pages behind the lock', (
    tester,
  ) async {
    appStateSettings[SettingKey.biometricEnabled] = '1';

    await withApp(tester, () async {
      unawaited(
        navigatorKey.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: TextField()),
          ),
        ),
      );
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'half written');

      auth.answer = false;
      leave(tester);
      clock = clock.add(const Duration(minutes: 5));
      comeBack(tester);
      await settle(tester);
      expect(lockScreen, findsOneWidget);
      await backGesture(tester);

      service.isLocked.value = false;
      await settle(tester);
      expect(find.text('half written'), findsOneWidget);

      // Without the lock, the gesture goes back again
      await backGesture(tester);
      expect(find.text('half written'), findsNothing);
    });
  });

  testWidgets('the navigation bar follows the theme of the app, also in a page '
      'with an app bar', (tester) async {
    // Android keeps what is not sent again
    final bar = <Object?, Object?>{};
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setSystemUIOverlayStyle') {
        bar.addAll(
          {...call.arguments as Map}..removeWhere((_, value) => value == null),
        );
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    appStateSettings[SettingKey.biometricEnabled] = '0';
    const app = MaterialAppContainer(
      themeMode: ThemeMode.system,
      accentColor: 'auto',
      amoledMode: false,
    );
    Future<void> pump(ThemeData theme) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          themeAnimationDuration: Duration.zero,
          builder: app.buildOverPages,
          home: Scaffold(appBar: AppBar()),
        ),
      );
      await tester.pump();
    }

    await pump(ThemeData.light());
    await pump(ThemeData.dark());

    expect(
      bar['systemNavigationBarColor'],
      ThemeData.dark().scaffoldBackgroundColor.toARGB32(),
    );
    expect(bar['systemNavigationBarIconBrightness'], '${Brightness.light}');
  });

  testWidgets('what the user was typing is still there after unlocking, and it '
      'can not be seen before', (tester) async {
    appStateSettings[SettingKey.biometricEnabled] = '1';
    await pumpGate(tester);
    await tester.enterText(find.byType(TextField), 'half written');

    leave(tester);
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(AppLockGate),
        matching: find.byType(ColoredBox),
      ),
      findsWidgets,
    );

    auth.answer = false;
    clock = clock.add(const Duration(minutes: 5));
    comeBack(tester);
    await tester.pump();
    await tester.pump();
    expect(find.text('half written'), findsNothing);

    auth.answer = true;
    await tester.tap(find.byIcon(Icons.fingerprint));
    await tester.pump();
    await tester.pump();
    expect(lockScreen, findsNothing);
    expect(find.text('half written'), findsOneWidget);
  });

  testWidgets('the prompt itself does not lock the app again', (tester) async {
    appStateSettings[SettingKey.biometricEnabled] = '1';
    await pumpGate(tester);

    // The PIN of the phone is asked in another activity
    auth.onPrompt = () {
      leave(tester);
      clock = clock.add(const Duration(minutes: 1));
      comeBack(tester);
    };
    expect(await service.authenticate('x'), DeviceAuthResult.success);
    expect(service.isLocked.value, isFalse);

    // But leaving during the prompt and not passing it does
    auth.answer = false;
    expect(await service.authenticate('x'), DeviceAuthResult.failed);
    expect(service.isLocked.value, isTrue);
  });

  testWidgets('without a screen lock in the phone, nobody is locked out', (
    tester,
  ) async {
    auth.isSecure = false;
    var passed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: BiometricLockScreen(onAuthenticated: () => passed = true),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(passed, isTrue);
  });

  test('a temporary error does not open the app', () async {
    auth.onPrompt = () => throw PlatformException(code: 'NotAvailable');
    expect(await service.authenticate('x'), DeviceAuthResult.failed);
  });

  group('the setting', () {
    Future<void> tapSwitch(WidgetTester tester) async {
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            scaffoldMessengerKey: snackbarKey,
            home: Builder(
              builder: (context) => Theme(
                data: getThemeData(
                  context,
                  isDark: false,
                  amoledMode: false,
                  lightDynamic: null,
                  darkDynamic: null,
                  accentColor: 'auto',
                ),
                child: const AppLockSettingsPage(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byType(Switch), warnIfMissed: false);
      await settle(tester);
    }

    testWidgets('can not be enabled without a screen lock', (tester) async {
      auth.isSecure = false;
      appStateSettings[SettingKey.biometricEnabled] = '0';
      await tapSwitch(tester);
      expect(appStateSettings[SettingKey.biometricEnabled], '0');
    });

    testWidgets('is enabled after authenticating', (tester) async {
      appStateSettings[SettingKey.biometricEnabled] = '0';
      await tapSwitch(tester);
      expect(auth.prompts, 1);
      expect(appStateSettings[SettingKey.biometricEnabled], '1');
      expect(service.isLocked.value, isFalse);
    });

    testWidgets('can not be disabled without authenticating', (tester) async {
      auth.answer = false;
      appStateSettings[SettingKey.biometricEnabled] = '1';
      await tapSwitch(tester);
      expect(auth.prompts, 1);
      expect(appStateSettings[SettingKey.biometricEnabled], '1');
    });
  });
}
