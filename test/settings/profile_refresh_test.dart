import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:nitido/app/common/widgets/user_avatar_display.dart';
import 'package:nitido/app/settings/widgets/profile_hero_card.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';

import '../support/app_database.dart';
import '../support/app_pages_widgets.dart';

void main() {
  useAppDatabase();

  testWidgets('the profile displays the new name', (tester) async {
    await pumpApp(tester, const ProfileHeroCard());

    await real(
      tester,
      () => UserSettingService.instance.setItem(SettingKey.userName, 'Ana'),
    );
    await settle(tester);

    expect(find.text('Ana'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the avatar displays the new photo', (tester) async {
    final service = AttachmentsService.instance;
    const type = AttachmentOwnerType.userProfile;

    Future<void> upload(int red) => real(tester, () async {
      final folder = await Directory.systemTemp.createTemp('nitido_photo_');
      final source = File('${folder.path}/photo.png')
        ..writeAsBytesSync(
          img.encodePng(
            img.fill(
              img.Image(width: 8, height: 8),
              color: img.ColorRgb8(red, 0, 0),
            ),
          ),
        );
      await service.deleteByOwner(ownerType: type, ownerId: 'current');
      await service.attach(
        ownerType: type,
        ownerId: 'current',
        sourceFile: source,
        role: 'avatar',
      );
      await folder.delete(recursive: true);
    });

    String? photo() {
      final images = tester
          .widgetList<Image>(find.byType(Image))
          .map((image) => image.image)
          .whereType<FileImage>();
      return images.isEmpty ? null : images.single.file.path;
    }

    await pumpApp(tester, const UserAvatarDisplay(avatar: 'man'));
    expect(photo(), isNull);

    await upload(10);
    await settle(tester);
    final first = photo();
    expect(first, isNotNull);

    await upload(200);
    await settle(tester);
    expect(photo(), isNotNull);
    expect(photo(), isNot(first));

    await real(
      tester,
      () => service.deleteByOwner(ownerType: type, ownerId: 'current'),
    );
    await settle(tester);
    expect(photo(), isNull);

    await closeApp(tester);
  });

  testWidgets('the amounts are only blurred in the private mode', (
    tester,
  ) async {
    await pumpApp(tester, const CurrencyDisplayer(amountToConvert: 10));

    bool isBlurred() =>
        tester.widget<ImageFiltered>(find.byType(ImageFiltered)).enabled;

    for (final value in [true, false]) {
      await real(
        tester,
        () => PrivateModeService.instance.setPrivateMode(value),
      );
      await settle(tester);
      expect(isBlurred(), value);
    }

    await closeApp(tester);
  });
}
