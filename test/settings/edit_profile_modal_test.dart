import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:nitido/app/settings/widgets/edit_profile_modal.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../support/app_database.dart';
import '../support/app_widgets.dart';

void main() {
  useAppDatabase();
  setUp(setUpAppWidgets);

  final service = AttachmentsService.instance;
  var pickedPath = '';
  late Directory folder;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/image_picker'),
          (_) async => pickedPath,
        );
    folder = Directory.systemTemp.createTempSync('nitido_photos_');
  });
  tearDownAll(() => folder.deleteSync(recursive: true));

  String photo(int width) => (File(
    '${folder.path}/$width.jpg',
  )..writeAsBytesSync(img.encodeJpg(img.Image(width: width, height: 8)))).path;

  /// The widths of the saved photos
  Future<List<int>> saved(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        final attachments = await service.listByOwner(
          ownerType: AttachmentOwnerType.userProfile,
          ownerId: 'current',
        );
        return [
          for (final a in attachments)
            img
                .decodeJpg((await service.resolveFile(a)).readAsBytesSync())!
                .width,
        ];
      }))!;

  testWidgets('the photo is only replaced when the user saves', (tester) async {
    await tester.runAsync(
      () async => service.attach(
        ownerType: AttachmentOwnerType.userProfile,
        ownerId: 'current',
        role: 'avatar',
        sourceFile: File(photo(20)),
      ),
    );

    Future<void> choose(int width) async {
      pickedPath = photo(width);
      await openApp(tester, const EditProfileModal());
      await settle(tester, times: 10);
      await tester.enterText(find.byType(TextFormField), 'Ana');
      await tester.tap(find.byIcon(Icons.file_upload_outlined));
      await settle(tester, times: 10);
      await tester.tap(find.text(t.attachments.upload_from_gallery));
      await settle(tester, times: 20);
    }

    await choose(30);
    await closeApp(tester);
    expect(await saved(tester), [20]);

    await choose(40);
    await tester.tap(find.byIcon(Icons.check).last);
    // The avatar setting is the last thing that saving changes
    await settle(tester, done: () => appStateSettings[SettingKey.avatar] == '');
    await closeApp(tester);
    expect(await saved(tester), [40]);
  });
}
