import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:nitido/app/auth/app_lock_gate.dart';
import 'package:nitido/app/auth/auth_widgets.dart';
import 'package:nitido/app/auth/biometric_lock_screen.dart';
import 'package:nitido/app/auth/restricted_settings_step.dart';
import 'package:nitido/app/auth/returning_user_flow.dart';
import 'package:nitido/app/auth/session_dialogs.dart';
import 'package:nitido/app/auth/startup_error_screen.dart';
import 'package:nitido/app/auth/welcome_screen.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/app_lock_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auto_import/support/fake_listener.dart';
import '../../support/fake_local_auth.dart';
import '../../support/fonts.dart';

/// The screens before the app: the lock hides everything, and they can be used
/// with any theme, text size and screen.
void main() {
  late FakeLocalAuth auth;

  /// The color of what is behind the screen that is tested.
  final behind = ValueNotifier(Colors.white);
  final whatIsBehind = ValueListenableBuilder(
    valueListenable: behind,
    builder: (context, color, _) => ColoredBox(color: color),
  );

  setUpAll(() => LocaleSettings.setLocale(AppLocale.es));

  setUp(() {
    skipFontsDownload();
    LocalAuthPlatform.instance = auth = FakeLocalAuth()..answer = false;
    AppLockService.instance.isLocked.value = false;
    appStateSettings[SettingKey.font] = '0';
  });

  tearDown(() {
    appStateSettings.clear();
    appStateData.clear();
  });

  Widget app({
    required Widget home,
    bool dark = false,
    bool amoled = false,
    TransitionBuilder? builder,
  }) => TranslationProvider(
    child: Builder(
      builder: (context) => MaterialApp(
        theme: getThemeData(
          context,
          isDark: dark,
          amoledMode: amoled,
          lightDynamic: null,
          darkDynamic: null,
          accentColor: 'auto',
        ),
        locale: TranslationProvider.of(context).flutterLocale,
        supportedLocales: AppLocaleUtils.supportedLocales,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: builder,
        home: home,
      ),
    ),
  );

  /// Runs the animations and what was started, without waiting for the ones
  /// that never end.
  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  Future<List<int>> pixels(WidgetTester tester, GlobalKey key) async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      return image.toByteData(format: ui.ImageByteFormat.rawRgba);
    });
    return bytes!.buffer.asUint8List();
  }

  /// Whether what is [behind] changes anything of what is seen: the screen is
  /// drawn with two colors behind.
  Future<bool> showsWhatIsBehind(WidgetTester tester, GlobalKey key) async {
    // An image that finishes loading would also change it
    for (final element in find.byType(Image).evaluate()) {
      final image = element.widget as Image;
      await tester.runAsync(() => precacheImage(image.image, element));
    }
    behind.value = const Color(0xFFFF00FF);
    await tester.pump();
    final first = await pixels(tester, key);

    behind.value = const Color(0xFF00FF00);
    await tester.pump();
    return !listEquals(first, await pixels(tester, key));
  }

  for (final (name, dark, amoled) in [
    ('light', false, false),
    ('dark', true, false),
    ('AMOLED', true, true),
  ]) {
    testWidgets(
      'the lock screen is opaque, with bars that can be read, $name',
      (tester) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: app(
              dark: dark,
              amoled: amoled,
              home: Stack(
                fit: StackFit.expand,
                children: [
                  whatIsBehind,
                  BiometricLockScreen(onAuthenticated: () {}),
                ],
              ),
            ),
          ),
        );
        await frames(tester);

        expect(await showsWhatIsBehind(tester, key), isFalse);

        final background = Theme.of(
          tester.element(find.byType(BiometricLockScreen)),
        ).scaffoldBackgroundColor;
        final icons = dark ? Brightness.light : Brightness.dark;
        final style = SystemChrome.latestStyle!;
        expect(style.statusBarIconBrightness, icons);
        expect(style.systemNavigationBarIconBrightness, icons);
        expect(style.systemNavigationBarColor, background);
        await close(tester);
      },
    );

    testWidgets('nothing is seen of the app when leaving it, $name', (
      tester,
    ) async {
      appStateSettings[SettingKey.biometricEnabled] = '1';
      appStateData[AppDataKey.onboarded] = '1';
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: app(
            dark: dark,
            amoled: amoled,
            builder: (context, child) => AppLockGate(child: child!),
            home: whatIsBehind,
          ),
        ),
      );
      expect(await showsWhatIsBehind(tester, key), isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(await showsWhatIsBehind(tester, key), isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(await showsWhatIsBehind(tester, key), isTrue);
      await close(tester);
    });
  }

  group('with a very large text in a small screen', () {
    void shrink(WidgetTester tester) {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
    }

    Future<void> reach(WidgetTester tester, Finder finder) async {
      await tester.ensureVisible(finder);
      await frames(tester);
      expect(finder.hitTestable(), findsOneWidget);
    }

    // An overflow makes the test fail

    testWidgets('the welcome screen', (tester) async {
      shrink(tester);
      await tester.pumpWidget(app(home: const WelcomeScreen()));
      await frames(tester);

      await reach(tester, find.text('Iniciar con Google'));
      await reach(tester, find.text('Continuar sin cuenta'));
      await reach(
        tester,
        find.text(AppLocale.es.buildSync().backup.import.restore_backup),
      );
      await close(tester);
    });

    testWidgets('the welcome back', (tester) async {
      shrink(tester);
      await tester.pumpWidget(
        app(home: const ReturningUserFlow(displayName: 'Maximiliano')),
      );
      await frames(tester);

      await reach(tester, find.text('Continuar'));
      await close(tester);
    });

    testWidgets('the lock screen', (tester) async {
      shrink(tester);
      await tester.pumpWidget(
        app(home: BiometricLockScreen(onAuthenticated: () {})),
      );
      await frames(tester);
      final retry = find.text(AppLocale.es.buildSync().ui_actions.retry);

      await reach(tester, find.byIcon(Icons.fingerprint));
      await reach(tester, retry);
      await tester.tap(retry);
      await frames(tester);
      expect(auth.prompts, 2);
      await close(tester);
    });

    testWidgets('a question about the data shows what it is about', (
      tester,
    ) async {
      shrink(tester);
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
      await tester.pumpWidget(app(home: const Scaffold()));
      await frames(tester);
      const message = 'Si empiezas limpio, se borrará para siempre.';

      unawaited(
        showDangerDialog(
          tester.element(find.byType(Scaffold)),
          title: 'Aquí ya hay datos',
          message: message,
          confirmText: 'Borrar',
        ),
      );
      await frames(tester);

      // Two lines of it at least, without scrolling
      final view = find.ancestor(
        of: find.text(message),
        matching: find.byType(SingleChildScrollView),
      );
      final seen = tester
          .getRect(find.text(message))
          .intersect(tester.getRect(view.first));
      expect(seen.height, greaterThan(70));
      await close(tester);
    });

    testWidgets('the startup error', (tester) async {
      shrink(tester);
      await tester.pumpWidget(
        TranslationProvider(child: StartupErrorApp(onRetry: () async {})),
      );
      await frames(tester);
      final t = AppLocale.es.buildSync();

      await reach(tester, find.text(t.ui_actions.retry));
      await reach(tester, find.text(t.startup_error.export));
      await close(tester);
    });
  });

  group('in a small phone the buttons are seen without scrolling', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      // What the check of the permissions asks to Android
      for (final (name, answer) in [
        ('com.nitido.capture/quirks', 'stock'),
        ('dev.fluttercommunity.plus/device_info', null),
        ('flutter.baseflow.com/permissions/methods', 0), // Denied
      ]) {
        final channel = MethodChannel(name);
        messenger.setMockMethodCallHandler(channel, (_) async => answer);
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      }
    });

    /// With the status and navigation bars of Android.
    void resize(WidgetTester tester, Size size, double textScale) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
    }

    /// The [step] as the welcome back shows it.
    Widget inTheFlow(Widget step) => AuthScaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: step,
      ),
    );

    /// The whole button, not cut by the screen nor by what scrolls.
    void expectSeen(String label) {
      final button = find.ancestor(
        of: find.text(label),
        matching: find.bySubtype<ButtonStyleButton>(),
      );
      for (final edge in [const Alignment(0, -0.9), const Alignment(0, 0.9)]) {
        expect(button.hitTestable(at: edge), findsOneWidget, reason: label);
      }
    }

    for (final (width, textScale) in [
      (360.0, 1.0),
      (360.0, 1.3),
      (320.0, 2.0),
    ]) {
      final name = '${width.toInt()} wide, text at $textScale';

      testWidgets('in the welcome screen, $name', (tester) async {
        resize(tester, Size(width, 640), textScale);
        await tester.pumpWidget(app(home: const WelcomeScreen()));
        await frames(tester);

        expectSeen('Iniciar con Google');
        expectSeen('Continuar sin cuenta');
        await close(tester);
      });

      testWidgets('in the restricted settings, $name', (tester) async {
        resize(tester, Size(width, 640), textScale);
        await tester.pumpWidget(
          app(
            home: inTheFlow(
              RestrictedSettingsStep(onContinue: () {}, onOpenAppInfo: () {}),
            ),
          ),
        );
        await frames(tester);
        final t = AppLocale.es.buildSync().onboarding.restricted_settings;

        expectSeen(t.cta_primary);
        expectSeen(t.cta_skip);
        await close(tester);
      });

      testWidgets('to activate the notifications, $name', (tester) async {
        // With the square letters of the tests, the picture of the phone (of
        // the onboarding) does not fit in its own frame
        final onError = FlutterError.onError!;
        FlutterError.onError = (details) {
          if (!'$details'.contains('v3_notif_access_mockup')) onError(details);
        };
        addTearDown(() => FlutterError.onError = onError);
        final listener = FakeListener()..isGranted = false;
        resize(tester, Size(width, 640), textScale);
        await tester.pumpWidget(
          app(
            home: inTheFlow(
              ActivateListenerStep(
                isFinishing: false,
                onDone: () {},
                onBack: () {},
              ),
            ),
          ),
        );
        await frames(tester);

        expectSeen('Activar ahora');
        expectSeen('Omitir');

        listener.isGranted = true;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await frames(tester);
        expectSeen('Listo');
        await close(tester);
      });
    }
  });

  testWidgets('the startup error does not depend on the settings, and follows '
      'the theme of the phone', (tester) async {
    appStateSettings[SettingKey.font] = 'not a number';
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await tester.pumpWidget(
      TranslationProvider(child: StartupErrorApp(onRetry: () async {})),
    );
    await frames(tester);

    final theme = Theme.of(tester.element(find.byType(StartupErrorScreen)));
    expect(theme.brightness, Brightness.dark);
    expect(theme.textTheme.bodyMedium!.fontFamily, 'Nunito');
    await close(tester);
  });

  group('the restricted settings', () {
    // Not before the language is loaded
    Translations$onboarding$restricted_settings$en strings() =>
        AppLocale.es.buildSync().onboarding.restricted_settings;
    late String vendor;
    late List<String> taps;

    setUp(() {
      vendor = 'stock';
      taps = [];
      const channel = MethodChannel('com.nitido.capture/quirks');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => vendor);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    });

    Future<void> open(WidgetTester tester) async {
      await tester.pumpWidget(
        app(
          home: Scaffold(
            body: RestrictedSettingsStep(
              onContinue: () => taps.add('continue'),
              onOpenAppInfo: () => taps.add('app info'),
            ),
          ),
        ),
      );
      await frames(tester);
    }

    void leaveAndComeBack(WidgetTester tester) => [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);

    testWidgets('goes on after coming back from the settings', (tester) async {
      await open(tester);

      leaveAndComeBack(tester);
      await frames(tester);
      expect(find.text(strings().cta_done), findsNothing);

      await tester.tap(find.text(strings().cta_primary));
      leaveAndComeBack(tester);
      await frames(tester);
      await tester.tap(find.text(strings().cta_done));

      expect(taps, ['app info', 'continue']);
      await close(tester);
    });

    testWidgets('can be skipped', (tester) async {
      await open(tester);
      expect(find.text(strings().step1), findsOneWidget);
      // The drawing of the menu that the first step is about
      expect(find.byIcon(Icons.more_vert), findsOneWidget);

      await tester.tap(find.text(strings().cta_skip));

      expect(taps, ['continue']);
      await close(tester);
    });

    testWidgets('says where the setting is in a Xiaomi', (tester) async {
      vendor = 'xiaomi';
      await open(tester);

      expect(find.text(strings().step1_xiaomi), findsOneWidget);
      expect(find.text(strings().step2_xiaomi), findsOneWidget);
      expect(find.text(strings().step3), findsOneWidget);
      expect(find.byIcon(Icons.more_vert), findsNothing);
      await close(tester);
    });
  });
}
