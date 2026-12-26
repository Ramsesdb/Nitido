// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/settings/pages/general_settings.page.dart';
import 'package:nitido/core/utils/crash_reports.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../startup/startup_support.dart';
import '../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  testWidgets('the general settings turn the crash reports off', (
    tester,
  ) async {
    TestFirebaseCoreHostApi.setUp(FakeFirebaseHost());
    SharedPreferences.setMockInitialValues({});
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/firebase_crashlytics'),
      (call) async {
        calls.add(call.method);
        return {'isCrashlyticsCollectionEnabled': false};
      },
    );
    await tester.runAsync(Firebase.initializeApp);
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrapWithApp(const GeneralSettingsPage()));
    await settle(tester);
    await tester.tap(find.text('Enviar informes de fallos'));
    await settle(tester);

    final saved = await tester.runAsync(SharedPreferences.getInstance);
    expect(saved!.getBool('sendCrashReports'), isFalse);
    expect(CrashReports.isEnabled, isFalse);
    expect(calls, contains('Crashlytics#deleteUnsentReports'));
    await unmount(tester);
  });
}
