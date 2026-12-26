import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/auto_import/pending_imports.page.dart';
import 'package:nitido/app/transactions/recurrent_transactions_page.dart';
import 'package:nitido/app/transactions/transactions.page.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/core/services/auto_import/background/local_notification_service.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:nitido/main.dart';

import '../support/fake_listener.dart';
import '../support/review_app.dart';

void main() {
  useReviewApp();

  final isTapped = LocalNotificationService.instance.isPendingTapped;
  final payments = LocalNotificationService.instance.tappedPayments;
  late FakeListener listener;

  setUp(() => listener = FakeListener());
  tearDown(() async {
    isTapped.value = false;
    payments.value = null;
    appStateData.remove(AppDataKey.onboarded);
    AutoImportController.instance.dispose();
    await CaptureOrchestrator.instance.clearSources();
  });

  /// What the app shows once it is unlocked.
  Future<void> open(WidgetTester tester) async {
    appStateData[AppDataKey.onboarded] = '1';
    await tester.binding.setSurfaceSize(const Size(500, 1200));
    await tester.pumpWidget(
      TranslationProvider(
        child: Builder(
          builder: (context) => MaterialApp(
            scaffoldMessengerKey: snackbarKey,
            theme: getThemeData(
              context,
              isDark: false,
              amoledMode: false,
              lightDynamic: null,
              darkDynamic: null,
              accentColor: 'auto',
            ),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const Scaffold(
              body: InitialPageRouteNavigator(introSeen: true),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  bool isOpen() => find
      .byType(PendingImportsPage, skipOffstage: false)
      .evaluate()
      .isNotEmpty;

  testWidgets('tapping the notice with the app closed opens the movements', (
    tester,
  ) async {
    // Before the app is painted, or unlocked
    isTapped.value = true;
    await open(tester);
    final result = isOpen();
    await closeApp(tester);
    expect((result, isTapped.value), (true, false));
  });

  testWidgets('it also works with the app open, and only then', (tester) async {
    await open(tester);
    final before = isOpen();
    isTapped.value = true;
    await settle(tester);
    final after = isOpen();
    await closeApp(tester);
    expect((before, after), (false, true));
  });

  for (final (payload, page) in [
    (
      LocalNotificationService.recurringPaymentsPayload,
      RecurrentTransactionPage,
    ),
    (LocalNotificationService.duePaymentsPayload, TransactionsPage),
  ]) {
    testWidgets('tapping a reminder of $payload opens them', (tester) async {
      // Before the app is painted, or unlocked
      payments.value = payload;
      await open(tester);
      final result = find.byType(page, skipOffstage: false).evaluate().length;
      await closeApp(tester);
      expect((result, payments.value), (1, null));
    });
  }

  testWidgets('a lost access is told once', (tester) async {
    listener.isGranted = false;
    await onDb(tester, AutoImportController.instance.enableNotifications);
    await open(tester);
    final isTold = find.textContaining('Nitido cannot read').evaluate().length;
    await closeApp(tester);
    expect(isTold, 1);
  });

  testWidgets('a listener that Android does not connect is told too', (
    tester,
  ) async {
    listener.isConnected = false;
    await onDb(tester, AutoImportController.instance.enableNotifications);
    await open(tester);
    int told() =>
        find.textContaining('has not connected Nitido').evaluate().length;
    // Normally it is a matter of seconds
    final atFirst = told();
    await tester.pump(const Duration(seconds: 30));
    await settle(tester, 3);
    final later = told();
    await closeApp(tester);
    expect((atFirst, later), (0, 1));
  });
}
