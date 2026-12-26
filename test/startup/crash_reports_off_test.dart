// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/utils/crash_reports.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'startup_support.dart';

void main() {
  testWidgets('nothing is reported once the user turned the reports off', (
    tester,
  ) async {
    TestFirebaseCoreHostApi.setUp(FakeFirebaseHost());
    SharedPreferences.setMockInitialValues({'sendCrashReports': false});
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/firebase_crashlytics'),
          (call) async {
            calls.add(
              call.method == 'Crashlytics#setCrashlyticsCollectionEnabled'
                  ? '${call.method} ${call.arguments['enabled']}'
                  : call.method,
            );
            return {'isCrashlyticsCollectionEnabled': false};
          },
        );
    final flutterHook = FlutterError.onError;
    final platformHook = PlatformDispatcher.instance.onError;
    late bool hooked;
    late List<Object> escaped;

    await tester.runAsync(() async {
      useTempDocuments();
      escaped = launchApp(tester);
      await waitFor(() => splashReleased && uiMounted);
      final appHook = PlatformDispatcher.instance.onError;
      hooked = appHook != platformHook;
      if (!hooked) return;

      appHook!(StateError('broken'), StackTrace.current);
      // As the reports are sent without waiting for them
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    FlutterError.onError = flutterHook;
    PlatformDispatcher.instance.onError = platformHook;
    await closeApp(tester);

    expect(hooked, isTrue, reason: '$escaped');
    expect(CrashReports.isEnabled, isFalse);
    expect(calls, [
      'Crashlytics#setCrashlyticsCollectionEnabled false',
      'Crashlytics#deleteUnsentReports',
    ]);
  });
}
