import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/core/services/notifications/reminders_service.dart';

import '../auto_import/support/fake_listener.dart';
import '../support/reminders_plugin.dart';
import 'startup_support.dart';

void main() {
  testWidgets('the reminders are replaced once the app has started', (
    tester,
  ) async {
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (_) {};
    late bool isReplaced;

    await tester.runAsync(() async {
      useTempDocuments();
      FakeListener();
      // One left behind: a new install has the reminders off
      final plugin = FakeReminderPlugin()..install();
      plugin.scheduled[RemindersService.reviewId] = (
        title: 'Nitido',
        body: '',
        payload: '',
        date: DateTime.now().add(const Duration(days: 1)),
        android: const {},
      );
      launchApp(tester);
      isReplaced = await waitFor(() => plugin.scheduled.isEmpty);
      await RemindersService.instance.dispose();
      AutoImportController.instance.dispose();
    });

    await closeApp(tester);
    FlutterError.onError = previousOnError;
    expect(isReplaced, isTrue);
  });
}
