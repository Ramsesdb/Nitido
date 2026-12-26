import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/home/dashboard_widgets/dashboard_layout_body.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_layout.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry_bootstrap.dart';
import 'package:nitido/app/home/dashboard_widgets/widgets/exchange_rate_card_widget.dart';
import 'package:nitido/app/home/dashboard_widgets/widgets/quick_use/quick_action_dispatcher.dart';
import 'package:nitido/app/settings/pages/hidden_mode_settings.page.dart';
import 'package:nitido/app/settings/widgets/pin_modal.dart';
import 'package:nitido/app/transactions/form/transaction_form.page.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../support/app_database.dart';
import '../../support/hidden_mode.dart';
import '../../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();
  setUpAll(registerDashboardWidgets);

  testWidgets('the pending imports appear with the dashboard open', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithApp(
        DashboardLayoutBody(
          layout: DashboardLayout(
            schemaVersion: DashboardLayout.currentSchemaVersion,
            widgets: const [
              WidgetDescriptor(
                instanceId: 'pending',
                type: WidgetType.pendingImportsAlert,
                size: WidgetSize.fullWidth,
              ),
            ],
          ),
        ),
      ),
    );
    await settle(tester);
    final before = textOf(tester);

    await tester.runAsync(
      () => PendingImportService.instance.insertPendingImport(
        PendingImportsCompanion.insert(
          id: 'import',
          amount: 10,
          currencyId: 'USD',
          date: DateTime.now(),
          type: 'E',
          rawText: 'text',
          channel: 'sms',
          confidence: const Value(1),
          createdAt: Value(DateTime.now()),
        ),
      ),
    );
    await settle(tester);
    final withImport = textOf(tester);

    await tester.runAsync(() => db.delete(db.pendingImports).go());
    await settle(tester);
    final after = textOf(tester);
    await unmount(tester);

    expect(before, isEmpty);
    expect(withImport, contains('1 movimiento por revisar'));
    expect(withImport, isNot(contains('voz')));
    expect(after, isEmpty);
  });

  group('exchange rates', () {
    Future<String> showCard(
      WidgetTester tester, {
      required List<String> currencies,
    }) async {
      await tester.pumpWidget(
        wrapWithApp(ExchangeRateCardWidget(currencies: currencies)),
      );
      await settle(tester);
      final text = textOf(tester);
      await unmount(tester);

      return text;
    }

    testWidgets('always has the dollar, and says of what day the rates are', (
      tester,
    ) async {
      final lastWeek = DateTime.now().subtract(const Duration(days: 7));
      await tester.runAsync(() async {
        await addRate(485);
        await addRate(600, source: 'paralelo', date: lastWeek);
      });
      final text = await showCard(tester, currencies: ['VES', 'EUR']);

      expect(text, contains(r'$ USD|485.00|600.00|542.50'));
      expect(
        text,
        contains(
          'BCV: ${DateFormat.yMMMd().format(DateTime.now())} · '
          'Paralelo: ${DateFormat.yMMMd().format(lastWeek)}',
        ),
      );
    });

    testWidgets('writes the numbers as in the language', (tester) async {
      final locale = Intl.defaultLocale;
      Intl.defaultLocale = 'es';
      addTearDown(() => Intl.defaultLocale = locale);
      await tester.runAsync(() => addRate(1485.5));
      final text = await showCard(tester, currencies: ['VES']);

      expect(text, contains(r'$ USD|1.486|—'));
    });

    testWidgets('does not take the rate of a market for the other one', (
      tester,
    ) async {
      await tester.runAsync(() => addRate(485));
      final text = await showCard(tester, currencies: ['VES', 'EUR']);

      expect(text, contains(r'$ USD|485.00|—'));
      expect(text, isNot(contains('Prom.')));
      expect(text, isNot(contains('Paralelo: ')));
    });
  });

  group('quick actions', () {
    Future<void> run(WidgetTester tester, QuickActionId action) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(500, 1100);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        wrapWithApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => QuickActionDispatcher.run(action.name, context),
              child: const Text('run'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('run'));
      await settle(tester);
    }

    for (final action in [
      QuickActionId.newExpenseTransaction,
      QuickActionId.newIncomeTransaction,
      QuickActionId.newTransferTransaction,
    ]) {
      testWidgets('${action.name} needs an account', (tester) async {
        // The savings ones are not enough
        await tester.runAsync(
          () => addAccount('saving', type: AccountType.saving),
        );
        await run(tester, action);
        final form = find.byType(TransactionFormPage).evaluate().toList();
        final warning = find
            .text(t.home.should_create_account_message)
            .evaluate()
            .toList();
        await unmount(tester);

        expect(form, isEmpty);
        expect(warning, hasLength(1));
      });
    }

    testWidgets('newIncomeTransaction opens the form', (tester) async {
      await tester.runAsync(() => addAccount('usd'));
      await run(tester, QuickActionId.newIncomeTransaction);
      final form = tester.widget<TransactionFormPage>(
        find.byType(TransactionFormPage, skipOffstage: false),
      );
      await unmount(tester);

      expect(form.mode?.name, 'income');
    });

    group('toggleHiddenMode', () {
      final hiddenMode = HiddenModeService.instance;

      setUp(enableHiddenMode);
      tearDown(() {
        appStateSettings.remove(SettingKey.hiddenModeEnabled);
        hiddenMode.unlockWithBiometric();
      });

      testWidgets('asks for the PIN to unlock', (tester) async {
        appStateSettings[SettingKey.hiddenModeEnabled] = '1';
        hiddenMode.lock();
        await run(tester, QuickActionId.toggleHiddenMode);
        final modal = find.byType(PinModal).evaluate().toList();
        await unmount(tester);

        expect(modal, hasLength(1));
        expect(hiddenMode.isLocked, isTrue);
      });

      testWidgets('locks', (tester) async {
        appStateSettings[SettingKey.hiddenModeEnabled] = '1';
        hiddenMode.unlockWithBiometric();
        await run(tester, QuickActionId.toggleHiddenMode);
        await unmount(tester);

        expect(hiddenMode.isLocked, isTrue);
      });

      testWidgets('opens its settings when it is off', (tester) async {
        appStateSettings[SettingKey.hiddenModeEnabled] = '0';
        await run(tester, QuickActionId.toggleHiddenMode);
        final page = find.byType(HiddenModeSettingsPage).evaluate().toList();
        await unmount(tester);

        expect(page, hasLength(1));
      });
    });
  });
}
