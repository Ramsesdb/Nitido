import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:nitido/app/common/widgets/user_avatar_display.dart';
import 'package:nitido/core/presentation/widgets/user_avatar.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';

import '../support/widgets.dart';

File _createImageFile(Directory folder, String name, int red) {
  final raster = img.Image(width: 120, height: 120);
  for (var y = 0; y < raster.height; y++) {
    for (var x = 0; x < raster.width; x++) {
      raster.setPixelRgba(x, y, red, 80, 120, 255);
    }
  }
  return File('${folder.path}/$name.png')
    ..writeAsBytesSync(img.encodePng(raster));
}

Future<Attachment> _attachAvatar(File source) =>
    AttachmentsService.instance.attach(
      ownerType: AttachmentOwnerType.userProfile,
      ownerId: 'current',
      sourceFile: source,
      role: 'avatar',
    );

void main() {
  useAppDatabaseInWidgets();

  late Directory sources;

  setUp(() {
    sources = Directory.systemTemp.createTempSync('nitido_avatar_test_');
  });

  tearDown(() async {
    await AttachmentsService.instance.deleteByOwner(
      ownerType: AttachmentOwnerType.userProfile,
      ownerId: 'current',
    );
    sources.deleteSync(recursive: true);
  });

  test('6.7 replace avatar leaves only latest row and file', () async {
    final first = await _attachAvatar(
      _createImageFile(sources, 'avatar_a', 120),
    );
    await AttachmentsService.instance.deleteById(first.id);
    final second = await _attachAvatar(
      _createImageFile(sources, 'avatar_b', 210),
    );

    final list = await AttachmentsService.instance.listByOwner(
      ownerType: AttachmentOwnerType.userProfile,
      ownerId: 'current',
    );

    expect(list, hasLength(1));
    expect(list.first.id, second.id);

    final firstResolved = await AttachmentsService.instance.resolveFile(first);
    final secondResolved = await AttachmentsService.instance.resolveFile(
      second,
    );

    expect(firstResolved.existsSync(), isFalse);
    expect(secondResolved.existsSync(), isTrue);
  });

  testWidgets('6.8 UserAvatarDisplay renders custom image or fallback preset', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithApp(const UserAvatarDisplay(avatar: 'man')),
    );
    await settle(tester);

    expect(find.byType(UserAvatar), findsOneWidget);

    await unmount(tester);
    await tester.runAsync(
      () => _attachAvatar(_createImageFile(sources, 'avatar_custom', 80)),
    );
    await tester.pumpWidget(
      wrapWithApp(const UserAvatarDisplay(avatar: 'man')),
    );
    await settle(tester);

    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(UserAvatar), findsNothing);
    await unmount(tester);
  });

  testWidgets('6.9 use preset path removes custom avatar and falls back', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final custom = await _attachAvatar(
        _createImageFile(sources, 'avatar_to_remove', 60),
      );
      await AttachmentsService.instance.deleteById(custom.id);
    });

    await tester.pumpWidget(
      wrapWithApp(const UserAvatarDisplay(avatar: 'woman')),
    );
    await settle(tester);

    expect(find.byType(UserAvatar), findsOneWidget);
    await unmount(tester);
  });

  test('6.10 no orphan files remain after avatar replace path', () async {
    final first = await _attachAvatar(
      _createImageFile(sources, 'avatar_orphan_a', 100),
    );
    await AttachmentsService.instance.deleteById(first.id);
    await _attachAvatar(_createImageFile(sources, 'avatar_orphan_b', 180));

    final removed = await AttachmentsService.instance.purgeOrphans();
    expect(removed, 0);
  });
}
