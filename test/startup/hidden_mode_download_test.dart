import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/shared/key_value_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/main.dart';

import 'startup_support.dart';

void main() {
  testWidgets('signing in on a new device keeps the savings hidden', (
    tester,
  ) async {
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (_) {};
    final service = HiddenModeService.instance;
    late bool enabled, locked;

    await tester.runAsync(() async {
      FlutterSecureStorage.setMockInitialValues({});
      useTempDocuments();
      launchApp(tester);
      await waitFor(
        () =>
            splashReleased &&
            find.byType(NitidoAppEntryPoint).evaluate().isNotEmpty,
      );

      // The order of the download: the settings, everything else and the PIN
      await UserSettingService.instance.setItem(
        SettingKey.hiddenModeEnabled,
        '1',
      );
      onGlobalAppStateRefresh!();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await service.writePinHashAndSalt('hash', 'salt');
      await service.init();

      enabled = await service.isEnabled();
      locked = service.isLocked;
    });

    await closeApp(tester);
    FlutterError.onError = previousOnError;
    expect((enabled, locked), (true, true));
  });
}
