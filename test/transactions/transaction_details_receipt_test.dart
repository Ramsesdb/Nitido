import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:nitido/app/transactions/transaction_details.page.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../support/app_database.dart';
import '../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  testWidgets('5.8 receipt chip appears only when receipt attachment exists', (
    tester,
  ) async {
    final transaction = (await tester.runAsync(() async {
      await addAccount('account');
      await addTransaction('receipt-tx', -25, account: 'account');

      return TransactionService.instance.getTransactionById('receipt-tx').first;
    }))!;
    final page = TransactionDetailsPage(
      transaction: transaction,
      heroTag: null,
    );

    await tester.pumpWidget(wrapWithApp(page));
    await settle(tester);

    final t = Translations.of(
      tester.element(find.byType(TransactionDetailsPage)),
    );
    expect(find.text(t.transaction.view_receipt), findsNothing);

    await unmount(tester);
    await tester.runAsync(() async {
      final source = File('${Directory.systemTemp.path}/nitido_receipt.png')
        ..writeAsBytesSync(img.encodePng(img.Image(width: 80, height: 80)));
      addTearDown(source.deleteSync);

      await AttachmentsService.instance.attach(
        ownerType: AttachmentOwnerType.transaction,
        ownerId: transaction.id,
        sourceFile: source,
        role: 'receipt',
      );
    });

    await tester.pumpWidget(wrapWithApp(page));
    await settle(tester);

    expect(find.text(t.transaction.view_receipt), findsOneWidget);
    await unmount(tester);
  });
}
