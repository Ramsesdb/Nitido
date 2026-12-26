import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';

import '../../../support/app_database.dart';
import '../../../support/hidden_mode.dart';

void main() {
  useAppDatabase();
  setUpAll(enableHiddenMode);

  test('the visible accounts keep coming after nobody listens', () async {
    final service = HiddenModeService.instance;
    await addAccount('normal');
    await addAccount('saving', type: AccountType.saving);

    service.unlockWithBiometric();
    await expectLater(
      service.visibleAccountIdsStream,
      emitsThrough(unorderedEquals(['normal', 'saving'])),
    );

    service.lock();
    await expectLater(
      service.visibleAccountIdsStream,
      emitsThrough(['normal']),
    );
  });
}
