import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/recurrent_transactions_page.dart';
import 'package:nitido/app/transactions/transactions.page.dart';
import 'package:nitido/app/transactions/widgets/transaction_list.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_tile.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../support/app_database.dart';
import '../support/hidden_mode.dart';
import '../support/app_pages_widgets.dart';

void main() {
  useAppDatabase();

  DateTime inDays(int days) => DateTime.now().add(Duration(days: days));

  List<String> displayed(WidgetTester tester) => [
    for (final tile in tester.widgetList<TransactionListTile>(
      find.byType(TransactionListTile),
    ))
      tile.transaction.id,
  ];

  group('list', () {
    testWidgets('it only reads again what has changed', (tester) async {
      await real(tester, () async {
        await addAccount('account');
        for (var i = 0; i < 50; i++) {
          await addTransaction('$i', -1, account: 'account', date: inDays(-i));
        }
      });

      final controller = ScrollController();
      late StateSetter rebuild;
      var filters = const TransactionFilterSet(accountsIDs: ['account']);

      await pumpApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return TransactionListComponent(
              filters: filters,
              isScrollable: true,
              limit: 40,
              scrollController: controller,
              onEmptyList: const Text('empty'),
            );
          },
        ),
      );

      await settleUntil(tester, () => displayed(tester).isNotEmpty);

      final list = tester.state<TransactionListComponentState>(
        find.byType(TransactionListComponent),
      );
      Stream<Object?> stream() => tester
          .widget<StreamBuilder<Object?>>(
            find
                .descendant(
                  of: find.byType(TransactionListComponent),
                  matching: find.byWidgetPredicate((w) => w is StreamBuilder),
                )
                .first,
          )
          .stream!;

      final first = stream();
      rebuild(
        () => filters = TransactionFilterSet(accountsIDs: ['account'].toList()),
      );
      await tester.pump();
      expect(stream(), same(first));

      Future<void> goToEnd() async {
        controller.jumpTo(controller.position.maxScrollExtent);
        await settle(tester);
      }

      final end = controller.position.maxScrollExtent;
      await goToEnd();
      expect(list.currentPage, 2);
      await settleUntil(
        tester,
        () => controller.position.maxScrollExtent > end,
      );

      // There are only 50, so there is not a third page
      await goToEnd();
      controller.jumpTo(controller.position.maxScrollExtent - 1);
      await goToEnd();
      expect(list.currentPage, 2);
      expect(displayed(tester), contains('49'));

      rebuild(() => filters = const TransactionFilterSet(minValue: 100));
      await settle(tester);
      expect(stream(), isNot(same(first)));
      expect(find.text('empty'), findsOneWidget);

      await closeApp(tester);
      // The list does not own the controller, but it does not use it anymore
      // ignore: invalid_use_of_protected_member
      expect(controller.hasListeners, isFalse);
      controller.dispose();
    });
  });

  group('transactions page', () {
    testWidgets('its title is not cut on a narrow screen', (tester) async {
      await pumpApp(tester, const TransactionsPage());
      tester.view.physicalSize = const Size(360, 640);
      await settle(tester);

      // There is a back button and three actions
      final title = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(t.transaction.display(n: 10)),
        ),
      );
      expect(find.byType(BackButton), findsOneWidget);
      expect(title.didExceedMaxLines, isFalse);
      expect(
        title.getMaxIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(title.size.width),
      );

      await closeApp(tester);
    });

    testWidgets('removing the chip of a type updates the list', (tester) async {
      await real(tester, () async {
        await addAccount('account');
        await addTransaction('expense', -7, account: 'account');
        await addTransaction('income', 100, account: 'account');
      });
      await pumpApp(
        tester,
        TransactionsPage(
          filters: TransactionFilterSet(
            transactionTypes: [TransactionType.expense, TransactionType.income],
          ),
        ),
      );
      await settleUntil(tester, () => displayed(tester).length == 2);
      expect(displayed(tester), unorderedEquals(['expense', 'income']));

      final chip = find.ancestor(
        of: find.text(
          TransactionType.income.displayName(
            tester.element(find.byType(TransactionsPage)),
            plural: true,
          ),
        ),
        matching: find.byType(RawChip),
      );
      await tester.tap(
        find.descendant(of: chip, matching: find.byType(Icon)).last,
      );
      await settle(tester, 30);
      expect(displayed(tester), ['expense']);

      await closeApp(tester);
    });

    testWidgets('the filters of the sheet update the list', (tester) async {
      await real(tester, () async {
        await addAccount('account');
        await addTransaction('expense', -7, account: 'account');
        await addTransaction('income', 100, account: 'account');
        await addTransaction(
          'voided',
          -100,
          account: 'account',
          status: TransactionStatus.voided,
        );
      });
      await pumpApp(tester, const TransactionsPage());
      await settleUntil(tester, () => displayed(tester).length == 3);

      final context = tester.element(find.byType(TransactionsPage));

      Future<void> toggle(String label) async {
        await tester.tap(find.byIcon(Icons.filter_alt_outlined).first);
        await settle(tester);
        final chip = find.ancestor(
          of: find.text(label),
          matching: find.byWidgetPredicate(
            (w) => w is ChoiceChip || w is FilterChip,
          ),
        );
        await tester.ensureVisible(chip);
        await settle(tester, 4);
        await tester.tap(chip);
        await settle(tester, 4);
        await tester.tap(find.text(t.ui_actions.apply));
        await settle(tester, 30);
      }

      final income = TransactionType.income.displayName(context, plural: true);
      final voided = TransactionStatus.voided.displayName(context);

      await toggle(voided);
      expect(displayed(tester), unorderedEquals(['expense', 'income']));
      // From here on, there is already a list of statuses and of types
      await toggle(TransactionStatus.reconciled.displayName(context));
      expect(displayed(tester), isEmpty);
      await toggle(TransactionStatus.reconciled.displayName(context));
      expect(displayed(tester), unorderedEquals(['expense', 'income']));

      final transfer = TransactionType.transfer.displayName(
        context,
        plural: true,
      );
      await toggle(transfer);
      await toggle(income);
      expect(displayed(tester), ['expense']);
      await toggle(income);
      expect(displayed(tester), unorderedEquals(['expense', 'income']));

      await closeApp(tester);
    });

    testWidgets('the search waits for the user to stop typing', (tester) async {
      await real(tester, () async {
        await addAccount('account');
        await addTransaction('1', -1, account: 'account');
      });
      await pumpApp(tester, const TransactionsPage());
      expect(displayed(tester), ['1']);

      TransactionFilterSet filters() => tester
          .widget<TransactionListComponent>(
            find.byType(TransactionListComponent),
          )
          .filters;

      await tester.tap(find.byIcon(Icons.search));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(find.byType(TextField), 'no');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField), 'nothing');
      await tester.pump(const Duration(milliseconds: 200));
      expect(filters().searchValue, '');

      await tester.pump(const Duration(milliseconds: 200));
      expect(filters().searchValue, 'nothing');
      await settle(tester);
      expect(displayed(tester), isEmpty);

      await tester.tap(find.byIcon(Icons.close));
      await settle(tester);
      expect(displayed(tester), ['1']);

      await closeApp(tester);
    });

    testWidgets('it never displays the hidden accounts', (tester) async {
      await real(tester, () async {
        await addAccount('savings', type: AccountType.saving);
        await addTransaction('secret', -1, account: 'savings');
        await enableHiddenMode();
      });

      await pumpApp(tester, const SizedBox());
      unawaited(
        navigatorKey.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const TransactionsPage()),
        ),
      );

      for (var i = 0; i < 40; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 20));

        for (final list in tester.widgetList<TransactionListComponent>(
          find.byType(TransactionListComponent, skipOffstage: false),
        )) {
          expect(list.filters.excludeAccountsIDs, ['savings']);
        }
      }
      expect(find.byType(TransactionListComponent), findsOneWidget);
      expect(displayed(tester), isEmpty);

      await closeApp(tester);
    });
  });

  group('recurrent transactions', () {
    double total(WidgetTester tester) => tester
        .widget<CurrencyDisplayer>(find.byType(CurrencyDisplayer).last)
        .amountToConvert;

    setUp(() async {
      await addAccount('account');
      await addAccount('other');
      await addAccount('bolivars', currency: 'VES');

      for (final (id, value, days) in [
        ('rent', -300.0, 20),
        ('salary', 1000.0, 5),
        ('gym', -40.0, -2),
      ]) {
        await addTransaction(
          id,
          value,
          account: 'account',
          date: inDays(days),
          status: null,
          repeatEach: Periodicity.month,
        );
      }
      await addTransaction(
        'transfer',
        500,
        account: 'account',
        to: 'other',
        date: inDays(10),
        repeatEach: Periodicity.month,
      );
    });

    testWidgets('the next ones go first, and the transfers do not count', (
      tester,
    ) async {
      await pumpApp(tester, const RecurrentTransactionPage());
      await settleUntil(tester, () => displayed(tester).isNotEmpty);

      expect(displayed(tester), ['gym', 'salary', 'transfer', 'rent']);
      expect(total(tester), 660);
      expect(find.byIcon(Icons.repeat), findsNWidgets(4));

      await tester.tap(find.text(t.transaction.types.expense(n: 10)));
      await settle(tester);
      expect(displayed(tester), ['gym', 'rent']);
      expect(total(tester), -340);

      await tester.tap(find.text(t.transaction.types.income(n: 10)));
      await settle(tester);
      expect(displayed(tester), ['salary']);
      expect(total(tester), 1000);

      await closeApp(tester);
    });

    testWidgets('without a rate, it is not in the total', (tester) async {
      await real(
        tester,
        () => addTransaction(
          'internet',
          -50000,
          account: 'bolivars',
          date: inDays(1),
          repeatEach: Periodicity.month,
        ),
      );
      await pumpApp(tester, const RecurrentTransactionPage());
      await settleUntil(tester, () => displayed(tester).isNotEmpty);

      final amount = tester.widget<CurrencyDisplayer>(
        find.descendant(
          of: find.byWidgetPredicate(
            (w) => w is TransactionListTile && w.transaction.id == 'internet',
          ),
          matching: find.byType(CurrencyDisplayer),
        ),
      );
      expect(amount.amountToConvert, -50000);
      expect(amount.currency!.code, 'VES');
      expect(total(tester), 660);
      expect(
        find.byTooltip(t.currencies.missing_rate(currencies: 'VES')),
        findsOneWidget,
      );

      await real(tester, () => addRate(500));
      await settle(tester);
      expect(total(tester), closeTo(560, 1e-6));

      await closeApp(tester);
    });

    testWidgets('private mode also blurs the amount of each recurrence', (
      tester,
    ) async {
      await real(tester, () async {
        await addTransaction(
          'insurance',
          -5432,
          account: 'account',
          date: inDays(30),
          status: null,
          repeatEach: Periodicity.year,
        );
        await PrivateModeService.instance.setPrivateMode(true);
      });
      addTearDown(() => PrivateModeService.instance.setPrivateMode(false));

      await pumpApp(tester, const RecurrentTransactionPage());
      await settleUntil(tester, () => displayed(tester).isNotEmpty);

      // The total of the period is shown, so this one has its own amount too
      final perYear = find.textContaining(
        RegExp(r'5.?432.* / year'),
        findRichText: true,
      );
      expect(perYear, findsOneWidget);
      expect(
        find.ancestor(
          of: perYear,
          matching: find.byWidgetPredicate(
            (w) => w is ImageFiltered && w.enabled,
          ),
        ),
        findsOneWidget,
      );

      await closeApp(tester);
    });

    testWidgets('it converts the amount to the chosen period', (tester) async {
      await pumpApp(tester, const RecurrentTransactionPage());
      await settleUntil(tester, () => displayed(tester).isNotEmpty);
      await tester.tap(find.byIcon(Icons.swap_vert_rounded).last);
      await settle(tester);

      expect(total(tester), closeTo(660 * 12, 1));
      await closeApp(tester);
    });
  });

  test('two filters with the same values are equal', () {
    const filters = TransactionFilterSet(
      transactionTypes: [TransactionType.expense],
      minValue: 1,
    );

    expect(filters.copyWith(), filters);
    expect(filters.copyWith().hashCode, filters.hashCode);
    expect(filters.copyWith(minValue: 2), isNot(filters));
    expect(filters.copyWith(debtId: 'debt'), isNot(filters));
  });
}
