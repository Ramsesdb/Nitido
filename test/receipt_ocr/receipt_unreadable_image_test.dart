import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nitido/app/transactions/receipt_import/receipt_import_flow.dart';
import 'package:nitido/core/services/receipt_ocr/receipt_image_service.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class _FakePicker extends ImagePicker {
  _FakePicker(this.path);
  final String path;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async => XFile(path);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('an image that can not be read shows an error', (tester) async {
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    final dir = Directory.systemTemp.createTempSync('nitido_heic_');
    addTearDown(() => dir.deleteSync(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    final heic = File('${dir.path}/IMG_0001.HEIC')
      ..writeAsBytesSync([
        0, 0, 0, 24, ...ascii.encode('ftypheic'), 0, 0, 0, 0, //
        ...ascii.encode('mif1heic'),
        ...List.filled(2048, 0x5a),
      ]);

    late BuildContext ctx;
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          navigatorKey: navigatorKey,
          scaffoldMessengerKey: snackbarKey,
          home: Scaffold(
            body: Builder(
              builder: (c) {
                ctx = c;
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );

    Object? escaped;
    await tester.runAsync(() async {
      try {
        await ReceiptImportFlow.start(
          ctx,
          ImageSource.gallery,
          imageService: ReceiptImageService(picker: _FakePicker(heic.path)),
        );
      } catch (e) {
        escaped = e;
      }
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(escaped, isNull, reason: 'nobody else would catch it');
    expect(
      find.textContaining(t.transaction.receipt_import.error.image_corrupt),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpWidget(const SizedBox());
  });
}
