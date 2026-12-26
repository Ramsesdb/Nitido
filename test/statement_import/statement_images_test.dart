import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:nitido/app/accounts/statement_import/statement_import_flow.dart';
import 'package:nitido/core/constants/feature_flags.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/services/statement_import/image_pivot.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:pdfx/pdfx.dart' show PlatformNotSupportedException;

import '../support/app_database.dart';
import '../support/app_widgets.dart';

class _FakePicker extends FilePicker {
  late PlatformFile file;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async => FilePickerResult([file]);
}

/// Does the same as the renderer of Android: fills the page with the background
/// that it is asked for, and draws the text in black.
Map<String, Object> _renderPage(Map<dynamic, dynamic> arguments) {
  final width = (arguments['width'] as num).toInt();
  final height = (arguments['height'] as num).toInt();
  final hex = (arguments['backgroundColor'] as String).substring(1);
  final argb = int.parse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
  final alpha = argb >> 24 & 255;

  final page = img.Image(width: width, height: height, numChannels: 4)
    ..clear(
      alpha == 0
          ? img.ColorRgba8(0, 0, 0, 0)
          : img.ColorRgba8(
              argb >> 16 & 255,
              argb >> 8 & 255,
              argb & 255,
              alpha,
            ),
    );
  img.fillRect(
    page,
    x1: 100,
    y1: 100,
    x2: 600,
    y2: 130,
    color: img.ColorRgba8(0, 0, 0, 255),
    alphaBlend: false,
  );

  return {
    'width': width,
    'height': height,
    'data': img.encodePng(page, level: 1),
  };
}

void main() {
  useAppDatabase();
  setUp(setUpAppWidgets);

  final picker = _FakePicker();
  final answers = <List<Map<String, Object?>>>[];

  setUpAll(() {
    FilePicker.platform = picker;
    FlutterSecureStorage.setMockInitialValues({
      'ai_credentials_nexus': jsonEncode({'apiKey': 'k'}),
    });
  });

  /// A test where the AI gives the [answers].
  void testWithAi(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(
        name,
        (tester) => http.runWithClient(
          () => body(tester),
          () => MockClient(
            (_) async => http.Response(
              jsonEncode({
                'choices': [
                  {
                    'message': {
                      'content': jsonEncode({
                        'transactions': answers.removeAt(0),
                        'more': false,
                      }),
                    },
                  },
                ],
              }),
              200,
            ),
          ),
        ),
      );

  Future<StatementImportFlowState> open(WidgetTester tester) async {
    late Account account;
    await tester.runAsync(() async {
      await addAccount('bank', currency: 'VES');
      account = await readAccount('bank');
    });
    await openApp(tester, StatementImportFlow(account: account));
    return tester.state(find.byType(StatementImportFlow));
  }

  group('capture', () {
    final capture = t.statement_import.capture;

    Future<void> pick(WidgetTester tester, String name, Uint8List bytes) async {
      picker.file = PlatformFile(name: name, size: bytes.length, bytes: bytes);
      // pdfx complains, without waiting, that it does not support Linux
      await runZonedGuarded(() => tester.tap(find.text(capture.cta_file)), (
        error,
        stack,
      ) {
        if (error is! PlatformNotSupportedException) {
          Error.throwWithStackTrace(error, stack);
        }
      });
      final sheet = find.text(capture.missing_pivot_title);
      await settle(tester, done: () => sheet.evaluate().isNotEmpty);
      await tester.pump(const Duration(milliseconds: 500));
      expect(sheet, findsOneWidget);
    }

    Future<List<img.Image>> send(
      WidgetTester tester,
      StatementImportFlowState flow,
    ) async {
      // The AI has to be on for this, but here it does not matter
      await tester.tap(find.text(capture.missing_pivot_all_today));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(capture.missing_pivot_continue));
      await settle(tester, done: () => flow.images.isNotEmpty);
      final images = flow.images.map((i) => base64Decode(i.base64)).toList();
      await closeApp(tester);

      return images.map((bytes) => img.decodeJpg(bytes)!).toList();
    }

    testWidgets('an image that was discarded is not sent', (tester) async {
      Uint8List screenshot(int width) =>
          img.encodePng(img.Image(width: width, height: 40));

      final flow = await open(tester);
      await pick(tester, 'wrong.png', screenshot(40));
      await tester.tapAt(const Offset(10, 10));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await pick(tester, 'right.png', screenshot(90));
      final sent = await send(tester, flow);

      expect(sent.map((image) => image.width), [90]);
    }, skip: kEnableMultiImageImport);

    for (final (name, width, height) in [
      ('A4', 595.0, 842.0),
      ('Letter', 612.0, 792.0),
    ]) {
      testWidgets('a $name PDF is black text on white paper', (tester) async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('io.scer.pdf_renderer'),
              (call) async => switch (call.method) {
                'open.document.data' => {'id': 'd', 'pagesCount': 1},
                'open.page' => {'id': 'p', 'width': width, 'height': height},
                'render' => _renderPage(call.arguments as Map),
                _ => null,
              },
            );

        final flow = await open(tester);
        await pick(tester, 'statement.pdf', ascii.encode('%PDF'));
        final page = (await send(tester, flow)).single;
        final scale = page.width / (width * 2);

        expect(page.getPixel(5, 5).luminance, greaterThan(240));
        expect(
          page.getPixel((300 * scale).round(), (115 * scale).round()).luminance,
          lessThan(60),
        );
      });
    }
  });

  group('processing', () {
    Map<String, Object?> movement(
      double amount,
      String kind,
      String description,
    ) => {
      'amount': amount,
      'kind': kind,
      'date_hint': '2026-04-10',
      'description': description,
    };

    Future<StatementImportFlowState> process(
      WidgetTester tester,
      List<List<Map<String, Object?>>> images,
    ) async {
      answers
        ..clear()
        ..addAll(images);
      final flow = await open(tester);
      flow.goToProcessing(
        images: [
          for (var i = 0; i < images.length; i++)
            ImagePivot(
              base64: 'x' * (i + 1),
              resolvedPivot: DateTime(2026, 4, 10),
            ),
        ],
      );
      return flow;
    }

    testWithAi('keeps the equal movements of a statement', (tester) async {
      appStateSettings[SettingKey.nexusAiEnabled] = '1';
      final fee = movement(0.5, 'fee', 'COMISION');
      final flow = await process(tester, [
        [
          fee,
          fee,
          fee,
          movement(100, 'expense', 'TRANSFERENCIA'),
          movement(100, 'income', 'TRANSFERENCIA'),
        ],
      ]);
      await settle(tester, done: () => flow.matchingResults != null);
      final rows = flow.matchingResults!.map((r) => r.row.kind).toList();
      await closeApp(tester);

      expect(rows, ['fee', 'fee', 'fee', 'expense', 'income']);
    });

    testWithAi('does not repeat the ones of two captures', (tester) async {
      appStateSettings[SettingKey.nexusAiEnabled] = '1';
      final fee = movement(0.5, 'fee', 'COMISION');
      final flow = await process(tester, [
        [fee, fee],
        [fee, fee, movement(20, 'expense', 'COMPRA')],
      ]);
      await settle(tester, done: () => flow.matchingResults != null);
      final result = (flow.matchingResults!.length, flow.repeatedRows);
      await closeApp(tester);

      expect(result, (3, 2));
    });

    testWithAi('explains that the AI is off', (tester) async {
      appStateSettings[SettingKey.nexusAiEnabled] = '0';
      await process(tester, [[]]);
      final message = find.text(t.statement_import.ai_settings_cta);
      await settle(tester, done: () => message.evaluate().length == 1);
      expect(message, findsOneWidget);
      expect(answers, hasLength(1), reason: 'the image was sent');
      await closeApp(tester);
    });
  });
}
