import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/debts/components/debt_list.dart';
import 'package:nitido/app/debts/debt_details_page.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_tile.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/debts/debt_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/debt/debt_direction.enum.dart';

import '../support/app_database.dart';
import '../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  /// Midnight, as chosen in a date picker, [days] after today
  DateTime inDays(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + days);
  }

  testWidgets('the days left of a debt are the ones of the calendar', (
    tester,
  ) async {
    for (final (days, text, perDay) in [
      (1, 'En 1 día', '80.00'),
      (2, 'En 2 días', '40.00'),
    ]) {
      final debt = await tester.runAsync(() async {
        await db
            .into(db.debts)
            .insert(
              DebtInDB(
                id: 'loan$days',
                name: 'loan$days',
                type: DebtDirection.lent,
                iconId: 'wallet',
                currencyId: 'USD',
                initialAmount: 80,
                startDate: DateTime(2020),
                endDate: inDays(days),
              ),
            );
        return DebtService.instance.getDebtById('loan$days').first;
      });

      await tester.pumpWidget(
        wrapWithApp(DebtDetailsPage(debtInitialData: debt!)),
      );
      await settle(tester);
      final shown = textOf(tester);
      await unmount(tester);

      expect(shown, contains(text));
      expect(shown, matches('$perDay [^|]*/ día'));
    }
  });

  testWidgets('a debt of yesterday is overdue by one day in the list', (
    tester,
  ) async {
    final debt = await tester.runAsync(() async {
      await db
          .into(db.debts)
          .insert(
            DebtInDB(
              id: 'late',
              name: 'late',
              type: DebtDirection.lent,
              iconId: 'wallet',
              currencyId: 'USD',
              initialAmount: 80,
              startDate: DateTime(2020),
              // Less than 24 hours ago
              endDate: inDays(0).subtract(const Duration(minutes: 1)),
            ),
          );
      return DebtService.instance.getDebtById('late').first;
    });

    await tester.pumpWidget(wrapWithApp(DebtList(debts: [debt!])));
    await settle(tester);
    final shown = textOf(tester);
    await unmount(tester);

    expect(shown, contains('Vencido por 1 día'));
  });

  testWidgets('a payment of tomorrow is not one of today, and one of '
      'yesterday is late', (tester) async {
    final payments = await tester.runAsync(() async {
      await addAccount('a');
      final tomorrow = await addTransaction(
        'tomorrow',
        -10,
        account: 'a',
        date: inDays(1),
        repeatEach: Periodicity.month,
      );
      // Less than 24 hours ago
      final yesterday = await addTransaction(
        'yesterday',
        -10,
        account: 'a',
        date: inDays(0).subtract(const Duration(minutes: 1)),
        repeatEach: Periodicity.month,
      );

      return [
        for (final id in [tomorrow.id, yesterday.id])
          (await TransactionService.instance.getTransactionById(id).first)!,
      ];
    });

    final shown = <String>[];
    for (final payment in payments!) {
      await tester.pumpWidget(
        wrapWithApp(
          TransactionListTile(
            transaction: payment,
            periodicityInfo: Periodicity.month,
            heroTag: null,
          ),
        ),
      );
      await settle(tester);
      shown.add(textOf(tester));
      await unmount(tester);
    }

    expect(shown[0], contains('En 1 día'));
    expect(shown[0], isNot(contains('En 1 días')));
    expect(shown[1], contains('Atrasado por 1d'));
  });
}
