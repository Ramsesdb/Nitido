import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/accounts/account_form.dart';
import 'package:nitido/app/accounts/account_type_selector.dart';
import 'package:nitido/app/accounts/details/account_details_actions.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../support/app_database.dart';
import '../support/app_pages_widgets.dart';

void main() {
  useAppDatabase();

  Future<Account> getAccount(WidgetTester tester) => real(
    tester,
    () async =>
        (await AccountService.instance.getAccountById('account').first)!,
  );

  group('reopen an account', () {
    for (final (button, closingDate) in [
      (() => t.ui_actions.cancel, DateTime(2025, 3)),
      (() => t.ui_actions.confirm, null),
    ]) {
      testWidgets('it ends closed on $closingDate', (tester) async {
        await real(tester, () async {
          await addAccount('account');
          await db
              .update(db.accounts)
              .replace(
                (await db.select(db.accounts).getSingle()).copyWith(
                  closingDate: Value(DateTime(2025, 3)),
                ),
              );
        });
        final account = await getAccount(tester);

        await pumpApp(
          tester,
          Builder(
            builder: (context) => TextButton(
              onPressed: () => AccountDetailsActions.showReopenAccountDialog(
                context,
                account,
              ),
              child: const Text('open'),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await settle(tester);
        await tester.tap(find.text(button()));
        await settle(tester);

        expect((await getAccount(tester)).closingDate, closingDate);
        await closeApp(tester);
      });
    }
  });

  testWidgets('a new account reads a balance typed with separators', (
    tester,
  ) async {
    await pumpApp(tester, const AccountFormPage());
    await tester.enterText(find.byType(TextFormField).first, 'new');
    await tester.enterText(
      find.ancestor(
        of: find.text('${t.account.form.initial_balance} *'),
        matching: find.byType(TextFormField),
      ),
      '1.234,56',
    );
    await tester.tap(find.text(t.account.form.create).last);
    await settle(tester);

    final accounts = await real(tester, () => db.select(db.accounts).get());
    expect(accounts.single.iniValue, 1234.56);
    await closeApp(tester);
  });

  testWidgets('saving an account deleted meanwhile says so and closes', (
    tester,
  ) async {
    await real(tester, () => addAccount('account', iniValue: 100));
    await pumpApp(tester, AccountFormPage(account: await getAccount(tester)));
    // By the synchronization
    await real(tester, () => AccountService.instance.deleteAccount('account'));

    await tester.tap(find.text(t.account.form.edit).last);
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(t.account.form.gone), findsOneWidget);
    expect(find.byType(AccountFormPage), findsNothing);
    expect(await real(tester, () => db.select(db.accounts).get()), isEmpty);
    await closeApp(tester);
  });

  testWidgets('saving an account keeps what arrived while it was open', (
    tester,
  ) async {
    await real(tester, () => addAccount('account', iniValue: 100));

    await pumpApp(tester, AccountFormPage(account: await getAccount(tester)));
    // A movement captured while the form is open
    await real(tester, () => addTransaction('1', -10, account: 'account'));

    await tester.enterText(find.byType(TextFormField).first, 'renamed');
    await tester.tap(find.text(t.account.form.edit).last);
    await settle(tester);

    final account = await getAccount(tester);
    expect(account.name, 'renamed');
    expect(account.iniValue, 100);
    expect(
      await real(
        tester,
        () => AccountService.instance.getAccountMoney(account: account).first,
      ),
      90,
    );
    await closeApp(tester);
  });

  group('turn an account with movements into a savings one', () {
    Future<void> change(WidgetTester tester, String Function() button) async {
      FlutterSecureStorage.setMockInitialValues({});
      await real(tester, () async {
        await addAccount('account', iniValue: 100);
        await addTransaction('1', -10, account: 'account');
      });

      await pumpApp(tester, AccountFormPage(account: await getAccount(tester)));
      await tester.tap(
        find.descendant(
          of: find.byType(AccountTypeSelector),
          matching: find.text(t.account.types.saving),
        ),
      );
      await tester.pump();
      await tester.tap(find.text(t.account.form.edit).last);
      await settle(tester);

      expect(find.text(t.account.types.to_saving), findsOneWidget);
      await tester.tap(find.text(button()));
      await settle(tester);
    }

    testWidgets('it asks first', (tester) async {
      await change(tester, () => t.ui_actions.cancel);

      expect((await getAccount(tester)).type, AccountType.normal);
      await closeApp(tester);
    });

    testWidgets('it keeps the money, and the Hidden Mode hides it', (
      tester,
    ) async {
      await change(tester, () => t.ui_actions.confirm);

      final account = await getAccount(tester);
      expect(account.type, AccountType.saving);

      await real(tester, () async {
        final hiddenMode = HiddenModeService.instance;

        expect(await db.select(db.transactions).get(), hasLength(1));
        expect(
          await AccountService.instance.getAccountMoney(account: account).first,
          90,
        );

        // It is a shared stream: with a single subscription, it is not restarted
        final visible = <List<String>>[];
        final subscription = hiddenMode.visibleAccountIdsStream.listen(
          visible.add,
        );
        await hiddenMode.setPin('123456');
        await pumpEventQueue();
        expect(visible.last, isEmpty);
        await hiddenMode.unlock('123456');
        await pumpEventQueue();
        expect(visible.last, ['account']);
        await subscription.cancel();
      });

      await closeApp(tester);
    });
  });
}
