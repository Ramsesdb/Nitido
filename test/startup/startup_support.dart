import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/main.dart' as app;

import '../support/fonts.dart';

/// Temporary documents folder for the database of the app.
Directory useTempDocuments() {
  final root = Directory.systemTemp.createTempSync('nitido_startup_');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => root.path,
      );
  return root;
}

/// Runs the real `main()`, inside of `tester.runAsync`. Returns the errors that
/// were not caught, instead of failing: what matters is if the app shows
/// something.
List<Object> launchApp(WidgetTester tester) {
  skipFontsDownload();
  // testWidgets already painted a frame: go back to an app just opened
  tester.binding.resetFirstFrameSent();
  final escaped = <Object>[];
  runZonedGuarded(() => unawaited(app.main()), (e, _) => escaped.add(e));
  return escaped;
}

/// The system removes the splash when the engine receives the first frame.
bool get splashReleased => WidgetsBinding.instance.sendFramesToEngine;

/// Whether `runApp()` already showed the app or the error screen.
bool get uiMounted => find.byType(WidgetsApp).evaluate().isNotEmpty;

Future<bool> waitFor(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final clock = Stopwatch()..start();
  while (clock.elapsed < timeout) {
    if (condition()) return true;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  return condition();
}

/// So there are no animations nor queries left.
Future<void> closeApp(WidgetTester tester) async {
  if (!splashReleased) tester.binding.allowFirstFrame();
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}
