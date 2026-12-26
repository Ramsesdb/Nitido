import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/receipt_ocr/receipt_image_service.dart';

img.Image _photo(int w, int h) {
  final image = img.Image(width: w, height: h);
  for (final p in image) {
    p.setRgb(p.x % 255, p.y % 255, (p.x * p.y) % 255);
  }
  return image;
}

/// The longest time that the thread took to attend a timer of 5 ms
Future<Duration> longestFreeze(Future<void> Function() body) async {
  var longest = Duration.zero;
  final clock = Stopwatch()..start();
  void measure() {
    if (clock.elapsed > longest) longest = clock.elapsed;
    clock.reset();
  }

  final timer = Timer.periodic(
    const Duration(milliseconds: 5),
    (_) => measure(),
  );
  await body();
  measure();
  timer.cancel();
  return longest;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tmp;
  late AppDB db;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('nitido_img_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tmp.path,
        );
    db = AppDB.forTesting(NativeDatabase.memory());
  });
  tearDownAll(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  File jpg(String name, int w, int h) =>
      File('${tmp.path}/$name.jpg')
        ..writeAsBytesSync(img.encodeJpg(_photo(w, h), quality: 90));

  Future<File> attach(File source) async {
    final service = AttachmentsService.forTesting(db);
    return service.resolveFile(
      await service.attach(
        ownerType: AttachmentOwnerType.transaction,
        ownerId: 'tx',
        sourceFile: source,
      ),
    );
  }

  test('compressing a photo of 12 MP does not freeze the app', () async {
    final source = jpg('large', 4000, 3000);
    final frozen = await longestFreeze(
      () => ReceiptImageService().compressToTemp(source),
    );
    expect(frozen.inMilliseconds, lessThan(500));
  });

  test('attaching a photo of 12 MP does not freeze the app', () async {
    final source = jpg('large2', 4000, 3000);
    final frozen = await longestFreeze(() => attach(source));
    expect(frozen.inMilliseconds, lessThan(500));
  });

  test('a small image is not enlarged', () async {
    final small = jpg('small', 400, 800);
    final receipt = await ReceiptImageService().compressToTemp(small);
    final attached = await attach(small);
    for (final f in [receipt, attached]) {
      final out = img.decodeJpg(f.readAsBytesSync())!;
      expect((out.width, out.height), (400, 800));
    }
  });

  test('a compressed receipt is attached as it is', () async {
    final receipt = await ReceiptImageService().compressToTemp(
      jpg('receipt', 2000, 1500),
    );
    final attached = await attach(receipt);
    expect(
      listEquals(attached.readAsBytesSync(), receipt.readAsBytesSync()),
      isTrue,
    );
  });

  test('a rotated photo is sent upright', () async {
    final photo = _photo(1600, 1200)..exif.imageIfd.orientation = 6;
    final receipt = await ReceiptImageService().compressToTemp(
      File('${tmp.path}/rotated.jpg')..writeAsBytesSync(img.encodeJpg(photo)),
    );
    final bytes = receipt.readAsBytesSync();
    final size = img.JpegDecoder().startDecode(bytes)!;

    expect((size.width, size.height), (1200, 1600));
    expect(img.decodeJpgExif(bytes)?.imageIfd.orientation, anyOf(isNull, 1));
  });

  test('the transparent background becomes white', () async {
    final receipt = File('${tmp.path}/transparent.png')
      ..writeAsBytesSync(
        img.encodePng(img.Image(width: 50, height: 50, numChannels: 4)),
      );
    final result = await ReceiptImageService().compressToTemp(receipt);
    final pixel = img.decodeJpg(result.readAsBytesSync())!.getPixel(25, 25);

    expect(pixel.r, greaterThan(250));
  });
}
