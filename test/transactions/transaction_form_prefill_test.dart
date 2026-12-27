import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/form/transaction_form.page.dart';
import 'package:nitido/app/transactions/form/widgets/transaction_account_selector_row.dart';
import 'package:nitido/app/transactions/form/widgets/transaction_date_selector.dart';
import 'package:nitido/core/constants/fallback_categories.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/default_transaction_values.service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/transaction/transaction_form_field.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../support/app_database.dart';
import '../support/app_widgets.dart';
import '../support/hidden_mode.dart';

void main() {
  useAppDatabase();
  setUp(setUpAppWidgets);

  final save = find.byKey(const ValueKey('transaction_form_save_button'));

  Future<void> open(
    WidgetTester tester, {
    TransactionType type = TransactionType.expense,
    String category = 'category',
    String? account,
    String? bankRef = '000123',
  }) async {
    await openApp(
      tester,
      TransactionFormPage.fromReceipt(
        receiptPrefill: TransactionProposal.newProposal(
          accountId: account,
          amount: 1500,
          currencyId: 'VES',
          date: DateTime.now().subtract(const Duration(hours: 1)),
          type: type,
          bankRef: bankRef,
          rawText: 'Total Bs. 1.500,00 Tarjeta 1234',
          channel: CaptureChannel.receiptImage,
          confidence: 0.9,
          proposedCategoryId: category,
        ),
        pendingAttachmentPath: '',
      ),
    );
    await settle(tester, times: 20);
  }

  bool canSave(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(save).onPressed != null;

  Future<TransactionInDB> saveAndRead(WidgetTester tester) async {
    await tester.tap(save);
    await settle(tester, times: 20);
    final all = (await tester.runAsync(
      () => db.select(db.transactions).get(),
    ))!;
    await closeApp(tester);
    return all.single;
  }

  testWidgets('goes to an account with the currency of the receipt', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('dollars');
      await addAccount('bolivars', currency: 'VES');
    });
    await open(tester, account: 'dollars');
    final saved = await saveAndRead(tester);

    expect((saved.accountID, saved.value), ('bolivars', -1500));
  });

  testWidgets('the text of the receipt is not saved in the notes', (
    tester,
  ) async {
    await tester.runAsync(() => addAccount('bolivars', currency: 'VES'));
    await open(tester);
    final saved = await saveAndRead(tester);

    expect(saved.notes, contains('000123'));
    expect(saved.notes, isNot(contains('1234')));
    expect(saved.notes, isNot(contains('Total')));
  });

  testWidgets('a category that is not valid is replaced', (tester) async {
    await tester.runAsync(() => addAccount('bolivars', currency: 'VES'));
    await open(tester, type: TransactionType.income, category: 'invented');
    final saved = await saveAndRead(tester);

    expect(saved.categoryID, kFallbackIncomeCategoryId);
  });

  for (final (name, account, to) in [
    ('of a hidden account', 'savings', null),
    ('to a hidden account', 'daily', 'savings'),
  ]) {
    testWidgets('nothing of a movement $name is used again while locked', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await addAccount('daily');
        await addAccount('savings', type: AccountType.saving);
        await enableHiddenMode();
        await UserSettingService.instance.setItem(
          SettingKey.fieldsToUseLastUsedValue,
          jsonEncode([
            TransactionFormField.account.id,
            TransactionFormField.date.id,
            TransactionFormField.note.id,
          ]),
          updateGlobalState: true,
        );
        final last = await addTransaction(
          't1',
          to == null ? -20 : 20,
          account: account,
          to: to,
          date: DateTime(2024, 3, 1),
        );
        DefaultTransactionValuesService.lastCreatedTransaction.value = (
          transaction: last.copyWith(notes: const Value('note of savings')),
          tagIds: <String>[],
        );
      });
      addTearDown(() async {
        DefaultTransactionValuesService.lastCreatedTransaction.value = null;
        await UserSettingService.instance.setItem(
          SettingKey.fieldsToUseLastUsedValue,
          null,
          updateGlobalState: true,
        );
        await HiddenModeService.instance.disableHiddenMode('123456');
      });

      await openApp(
        tester,
        const TransactionFormPage(mode: TransactionType.expense),
      );
      await settle(tester, times: 20);
      final row = tester.widget<TransactionAccountSelectorRow>(
        find.byType(TransactionAccountSelectorRow),
      );
      final selector = tester.widget<TransactionDateSelector>(
        find.byType(TransactionDateSelector),
      );
      final texts = [
        for (final field in tester.widgetList<EditableText>(
          find.byType(EditableText, skipOffstage: false),
        ))
          field.controller.text,
      ];
      await closeApp(tester);

      expect(row.fromAccount?.id, 'daily');
      expect(selector.date.year, isNot(2024));
      expect(texts, isNot(contains('note of savings')));
    });
  }

  group('without an account in its currency', () {
    Future<void> chooseDollars(WidgetTester tester) async {
      await tester.tap(
        find
            .descendant(
              of: find.byType(TransactionAccountSelectorRow),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await settle(tester, times: 20);
      await tester.tap(find.text('dollars').last);
      await settle(tester, times: 20);
    }

    final error = t.transaction.receipt_import.error;

    testWidgets('the user chooses it and the amount is converted', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await addAccount('dollars');
        await addRate(500, date: DateTime(2020));
      });
      await open(tester);

      expect(find.textContaining(error.no_account(currency: 'VES')), findsOne);
      expect(canSave(tester), isFalse);

      await chooseDollars(tester);
      expect(
        find.textContaining(error.amount_converted(from: 'VES', to: 'USD')),
        findsOne,
      );
      // The message is over the button
      await tester.pump(const Duration(seconds: 10));
      await tester.pump(const Duration(seconds: 1));
      final saved = await saveAndRead(tester);

      expect((saved.accountID, saved.value), ('dollars', -3));
    });

    testWidgets('the amount follows the rate of the date', (tester) async {
      await tester.runAsync(() async {
        await addAccount('dollars');
        await addRate(300, date: DateTime(2020));
        await addRate(500);
      });
      await open(tester);
      await chooseDollars(tester);
      tester
          .widget<TransactionDateSelector>(find.byType(TransactionDateSelector))
          .onDateChanged(DateTime(2024, 5, 10));
      await tester.pump(const Duration(seconds: 10));
      await tester.pump(const Duration(seconds: 1));
      final saved = await saveAndRead(tester);

      expect((saved.date, saved.value), (DateTime(2024, 5, 10), -5));
    });

    testWidgets('has to type the amount without a rate', (tester) async {
      await tester.runAsync(() => addAccount('dollars'));
      await open(tester);
      await tester.pump(const Duration(seconds: 10));
      await tester.pump(const Duration(seconds: 1));
      await chooseDollars(tester);
      final warning = find.textContaining(
        error.amount_without_rate(from: 'VES', to: 'USD'),
      );
      expect(warning, findsOne);
      await tester.pump(const Duration(seconds: 10));
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('1500.00 VES'), findsOne);
      await tester.tap(save);
      await settle(tester, times: 20);
      final saved = await tester.runAsync(
        () => db.select(db.transactions).get(),
      );
      expect(saved, isEmpty);

      // It is converted if the rate arrives
      await tester.runAsync(() => addRate(500, date: DateTime(2020)));
      await settle(tester, times: 20);
      await tester.pump(const Duration(seconds: 10));
      await tester.pump(const Duration(seconds: 1));

      expect((await saveAndRead(tester)).value, -3);
    });
  });
}
