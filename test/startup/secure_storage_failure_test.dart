import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/main.dart';

import 'startup_support.dart';

void main() {
  testWidgets('without access to the PIN, the app starts with the savings '
      'hidden', (tester) async {
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (_) {};
    late List<Object> escaped;
    late bool started;

    await tester.runAsync(() async {
      useTempDocuments();
      await UserSettingService.instance.setItem(
        SettingKey.hiddenModeEnabled,
        '1',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
            (_) async => throw PlatformException(
              code: 'Exception encountered',
              message: 'javax.crypto.AEADBadTagException',
            ),
          );
      escaped = launchApp(tester);
      started = await waitFor(
        () =>
            splashReleased &&
            find.byType(NitidoAppEntryPoint).evaluate().isNotEmpty,
      );
    });
    await closeApp(tester);
    FlutterError.onError = previousOnError;

    expect(started, isTrue, reason: 'stuck in the splash: $escaped');
    expect(HiddenModeService.instance.isLocked, isTrue);
    expect(await HiddenModeService.instance.isEnabled(), isTrue);
  });
}
