import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/form/widgets/debt_link_banner.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/debts/debt_service.dart';
import 'package:nitido/core/models/debt/debt_direction.enum.dart';

import '../../support/app_database.dart';
import '../../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  testWidgets('the notice of the linked debt shows no tags', (tester) async {
    final debt = await tester.runAsync(() async {
      await db
          .into(db.debts)
          .insert(
            DebtInDB(
              id: 'banner',
              name: 'banner debt',
              type: DebtDirection.lent,
              iconId: 'wallet',
              currencyId: 'USD',
              initialAmount: 1,
              startDate: DateTime(2020),
            ),
          );
      return DebtService.instance.getDebtById('banner').first;
    });

    await tester.pumpWidget(wrapWithApp(DebtLinkBanner(debt: debt!)));
    final shown = textOf(tester);
    await unmount(tester);

    expect(shown, contains('banner debt'));
    expect(shown, isNot(contains('<')));
  });
}
