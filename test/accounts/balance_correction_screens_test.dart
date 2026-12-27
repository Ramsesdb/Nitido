import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/accounts/account_form.dart';
import 'package:nitido/app/accounts/details/account_details.dart';
import 'package:nitido/app/accounts/details/balance_correction_modal.dart';
import 'package:nitido/app/transactions/form/transaction_form.page.dart';
import 'package:nitido/app/transactions/utils/transaction_details.utils.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/widgets/bottom_sheet_footer.dart';
import 'package:nitido/core/services/auto_import/binance/binance_sync_state.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../auto_import/support/catch_up.dart';
import '../auto_import/support/fake_binance.dart';
import '../support/app_database.dart';
import '../support/app_pages_widgets.dart';
import '../support/hidden_mode.dart';

void main() {
  useCatchUpDatabase();
  setUp(() => db.delete(db.balanceCorrections).go());

  final corrections = BalanceCorrectionService.instance;

  Future<Account> getAccount(WidgetTester tester, [String id = 'account']) =>
      real(
        tester,
        () async => (await AccountService.instance.getAccountById(id).first)!,
      );

  Future<double> balance(WidgetTester tester, [String id = 'account']) =>
      real(tester, () => balanceOf(id));

  Future<List<BalanceCorrectionInDB>> saved(WidgetTester tester) =>
      real(tester, () => db.select(db.balanceCorrections).get());

  bool shows(String text) =>
      find.textContaining(text, findRichText: true).evaluate().isNotEmpty;

  Future<void> openSheet(WidgetTester tester, {String id = 'account'}) async {
    final account = await getAccount(tester, id);
    await pumpApp(
      tester,
      // With a scaffold, for the notices
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showBalanceCorrectionModal(context, account),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  Finder saveButton() => find.descendant(
    of: find.byType(BottomSheetFooter),
    matching: find.byType(FilledButton),
  );

  testWidgets('writes the real balance, and can be undone', (tester) async {
    await real(tester, () async {
      await addAccount('account', iniValue: 100);
      await addTransaction('t', -10, account: 'account');
      await addCaptured(account: 'account');
      await addCaptured(
        account: 'account',
        status: TransactionProposalStatus.duplicate,
      );
    });

    await openSheet(tester);
    final texts = t.account.balance_correction;
    expect(shows('90.00'), isTrue);
    expect(shows(texts.pending(n: 2)), isTrue);
    expect(tester.widget<FilledButton>(saveButton()).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '1.234,56');
    await settle(tester);
    expect(shows('1,234.56'), isTrue);
    expect(shows('1,144.56'), isTrue);
    await tester.tap(saveButton());
    await settle(tester);

    expect(await balance(tester), 1234.56);
    expect(shows(texts.saved), isTrue);
    await tester.tap(find.text(t.ui_actions.undo));
    await settle(tester);

    expect(await balance(tester), 90);
    expect(await saved(tester), isEmpty);
    await closeApp(tester);
  });

  testWidgets('fits a small screen with the keyboard open', (tester) async {
    await real(tester, () async {
      await addAccount('account', iniValue: 100);
      await addCaptured(account: 'account');
    });
    await openSheet(tester);
    tester.view.physicalSize = const Size(360, 640);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.enterText(find.byType(TextField), '-1.234,56');
    // An overflow fails the test by itself
    await settle(tester);

    expect(saveButton().hitTestable(), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a big amount with big text does not split the labels', (
    tester,
  ) async {
    await real(
      tester,
      () => addAccount('account', currency: 'VES', iniValue: 1250000),
    );
    await openSheet(tester);
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.enterText(find.byType(TextField), '1.300.000');
    await settle(tester);

    final texts = t.account.balance_correction;
    for (final label in [
      find.text(texts.app_balance),
      // Also the one of the field, above
      find.text(texts.real_balance).last,
      find.text(texts.difference),
    ]) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: label, matching: find.byType(RichText)),
      );
      // As wide as its longest word, at least
      expect(
        paragraph.size.width + 0.5,
        greaterThanOrEqualTo(paragraph.getMinIntrinsicWidth(double.infinity)),
        reason: paragraph.text.toPlainText(),
      );
    }
    await closeApp(tester);
  });

  testWidgets('does not take what it cannot read', (tester) async {
    await real(tester, () => addAccount('account', iniValue: 100));

    await openSheet(tester);
    await tester.enterText(find.byType(TextField), '12.345.6');
    await settle(tester, 2);

    expect(tester.widget<FilledButton>(saveButton()).onPressed, isNull);
    expect(find.text(t.general.validations.invalid_number), findsOneWidget);

    await tester.enterText(find.byType(TextField), '-5,5');
    await settle(tester, 2);
    await tester.tap(saveButton());
    await settle(tester);

    expect(await balance(tester), -5.5);
    await closeApp(tester);
  });

  testWidgets('a hidden account is not shown nor corrected', (tester) async {
    await real(tester, () async {
      await addAccount('account', iniValue: 100, type: AccountType.saving);
      await enableHiddenMode();
      await HiddenModeService.instance.unlock('123456');
    });
    addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));

    await openSheet(tester);
    await tester.enterText(find.byType(TextField), '500');
    // The app is locked with the sheet open
    await real(tester, () async => HiddenModeService.instance.lock());
    await settle(tester);

    expect(find.byType(TextField), findsNothing);
    expect(shows('100.00'), isFalse);
    expect(shows(t.settings.hidden_mode.hidden_account), isTrue);

    // What was written is still there after unlocking
    await real(tester, () => HiddenModeService.instance.unlock('123456'));
    await settle(tester);
    expect(find.text('500'), findsOneWidget);
    expect(await saved(tester), isEmpty);
    await closeApp(tester);
  });

  testWidgets('the balance that Binance keeps is updated from it', (
    tester,
  ) async {
    appStateSettings[SettingKey.autoImportEnabled] = '1';
    appStateSettings[SettingKey.binanceApiEnabled] = '1';
    addTearDown(() {
      appStateSettings.remove(SettingKey.autoImportEnabled);
      appStateSettings.remove(SettingKey.binanceApiEnabled);
      return CaptureOrchestrator.instance.clearSources();
    });
    final binance = FakeBinance()..spotUsdt = 100;
    await real(tester, () async {
      await addAccount('Binance', iniValue: 5);
      await BinanceSyncState(db).setBalanceDate(
        'Binance',
        DateTime.now().subtract(const Duration(days: 1)),
      );
      await CaptureOrchestrator.instance.registerSource(
        await binance.createSource(),
      );
    });

    await openSheet(tester, id: 'Binance');
    final texts = t.account.balance_correction;
    expect(find.byType(TextField), findsNothing);
    expect(shows(texts.followed), isTrue);
    await tester.tap(find.text(texts.update_from_binance));
    await settle(tester);

    expect(await balance(tester, 'Binance'), 100);
    expect(shows(texts.binance_done), isTrue);
    await closeApp(tester);
  });

  testWidgets('the details have the last one, which can be removed', (
    tester,
  ) async {
    await real(tester, () async {
      await addAccount('account', iniValue: 100);
      await corrections.add('account', 250);
    });

    await pumpApp(
      tester,
      AccountDetailsPage(
        account: await getAccount(tester),
        accountIconHeroTag: null,
      ),
    );
    final texts = t.account.balance_correction;
    expect(find.text(texts.last), findsOneWidget);
    expect(find.text(texts.title), findsOneWidget);

    await tester.tap(find.byTooltip(texts.remove));
    await settle(tester);
    await tester.tap(find.text(t.ui_actions.confirm));
    await settle(tester);

    expect(find.text(texts.last), findsNothing);
    expect(await balance(tester), 100);
    await closeApp(tester);
  });

  testWidgets('the form says when the date is already in the balance', (
    tester,
  ) async {
    await real(tester, () async {
      await addAccount('account', iniValue: 100);
      await addTransaction(
        't',
        -10,
        account: 'account',
        date: DateTime.now().subtract(const Duration(days: 2)),
      );
      await corrections.add('account', 250);
    });
    final transaction = await real(
      tester,
      () async =>
          (await TransactionService.instance.getTransactionById('t').first)!,
    );

    await pumpApp(tester, TransactionFormPage(transactionToEdit: transaction));

    expect(
      shows(t.account.balance_correction.included(accounts: 'account')),
      isTrue,
    );
    await closeApp(tester);
  });

  testWidgets('accepting today what was due before asks to look', (
    tester,
  ) async {
    await real(tester, () async {
      await addAccount('account', iniValue: 100);
      await addTransaction(
        't',
        -10,
        account: 'account',
        date: DateTime.now().subtract(const Duration(days: 2)),
        status: TransactionStatus.pending,
      );
      await corrections.add('account', 250);
    });
    final transaction = await real(
      tester,
      () async =>
          (await TransactionService.instance.getTransactionById('t').first)!,
    );
    await pumpApp(
      tester,
      Builder(
        builder: (context) => Column(
          children: [
            for (final action in getPayActions(context, transaction))
              TextButton(onPressed: action.onClick, child: Text(action.label)),
          ],
        ),
      ),
    );

    await tester.tap(find.text(t.transaction.next_payments.accept_today));
    await settle(tester);

    expect(shows(t.account.balance_correction.accept_today), isTrue);
    await tester.tap(find.text(t.ui_actions.cancel));
    await settle(tester);
    expect(await balance(tester), 250);
    await closeApp(tester);
  });

  group('editing the account', () {
    setUp(() async {
      await addAccount('account', iniValue: 100);
      await corrections.add(
        'account',
        250,
        date: DateTime.now().subtract(const Duration(days: 1)),
      );
    });

    testWidgets('the balance is corrected from there', (tester) async {
      await pumpApp(tester, AccountFormPage(account: await getAccount(tester)));
      await tester.tap(find.text(t.account.balance_correction.title));
      await settle(tester);

      expect(find.byType(BalanceCorrectionModal), findsOneWidget);
      await closeApp(tester);
    });

    testWidgets('the opening cannot be after a correction', (tester) async {
      final account = await getAccount(tester);
      await pumpApp(
        tester,
        AccountFormPage(
          account: Account.fromDB(
            account.copyWith(date: DateTime.now()),
            account.currency,
          ),
        ),
      );
      await tester.tap(find.text(t.account.form.edit).last);
      await settle(tester);

      expect(shows(t.account.balance_correction.opening_after), isTrue);
      expect((await getAccount(tester)).date, account.date);
      await closeApp(tester);
    });

    testWidgets('nor can its currency change', (tester) async {
      final account = await getAccount(tester);
      final ves = await real(
        tester,
        () => (db.select(
          db.currencies,
        )..where((c) => c.code.equals('VES'))).getSingle(),
      );
      await pumpApp(
        tester,
        AccountFormPage(account: Account.fromDB(account, ves)),
      );
      await tester.tap(find.text(t.account.form.edit).last);
      await settle(tester);

      expect(shows(t.account.balance_correction.currency_locked), isTrue);
      expect((await getAccount(tester)).currencyId, 'USD');
      await closeApp(tester);
    });

    testWidgets('nor can it be closed before it', (tester) async {
      final account = await getAccount(tester);
      await pumpApp(
        tester,
        ArchiveWarnDialog(currentBalance: 0, account: account),
      );
      await tester.runAsync(
        () => corrections.add(
          'account',
          0,
          date: DateTime.now().add(const Duration(hours: 1)),
        ),
      );
      await settle(tester);

      expect(shows(t.account.balance_correction.closing_before), isTrue);
      expect(tester.widget<FilledButton>(saveButton()).onPressed, isNull);
      await closeApp(tester);
    });
  });
}
