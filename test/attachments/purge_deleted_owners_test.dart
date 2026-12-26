import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';

import '../support/app_database.dart';

void main() {
  useAppDatabase();

  final service = AttachmentsService.instance;

  Future<File> attach(AttachmentOwnerType type, String owner) async {
    final folder = Directory.systemTemp.createTempSync('nitido_source_');
    final source = File('${folder.path}/file.bin')..writeAsStringSync('data');

    return service.resolveFile(
      await service.attach(ownerType: type, ownerId: owner, sourceFile: source),
    );
  }

  test(
    'deleting an account deletes the receipts of its transactions',
    () async {
      await addAccount('bank');
      await addAccount('other');
      await addTransaction('deleted', -10, account: 'bank');
      await addTransaction('alive', -10, account: 'other');
      final deleted = await attach(AttachmentOwnerType.transaction, 'deleted');
      final alive = await attach(AttachmentOwnerType.transaction, 'alive');
      final avatar = await attach(AttachmentOwnerType.userProfile, 'current');

      await AccountService.instance.deleteAccount('bank');

      expect(deleted.existsSync(), isFalse);
      expect(alive.existsSync(), isTrue);
      expect(avatar.existsSync(), isTrue);
      final left = await db.select(db.attachments).get();
      expect(left.map((a) => a.ownerId).toSet(), {'alive', 'current'});
    },
  );

  test('the ones from before are removed by the clean up', () async {
    final orphan = await attach(AttachmentOwnerType.transaction, 'nobody');

    await service.purgeOrphans();

    expect(orphan.existsSync(), isFalse);
  });
}
