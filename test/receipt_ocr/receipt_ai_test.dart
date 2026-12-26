import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/constants/fallback_categories.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/receipt_ocr/receipt_extractor_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    appStateSettings[SettingKey.nexusAiEnabled] = '1';
    appStateSettings[SettingKey.receiptAiEnabled] = '1';
  });
  tearDown(appStateSettings.clear);

  var system = '';

  Future<ExtractionResult> extract(
    Map<String, Object?> answer, {
    String ocr = 'FARMACIA C.A.\nFecha 21/04/2026 14:32\nTotal Bs. 1.500,00',
  }) => ReceiptExtractorService(
    multimodalComplete:
        ({
          required systemPrompt,
          required userPrompt,
          required imageBase64,
          temperature = 0.1,
        }) async {
          system = systemPrompt;
          return jsonEncode({
            'amount': 1500,
            'date': '2026-04-21T14:32:00',
            'type': 'E',
            ...answer,
          });
        },
  ).extractFromOcrTextWithAi(ocr, imageBase64: 'x', preferredCurrency: 'USD');

  test('the missing currency is the one of the receipt', () async {
    final result = await extract({});

    expect(result.proposal!.currencyId, 'VES');
  });

  test('a currency that nobody has read is marked', () async {
    final result = await extract({}, ocr: 'FARMACIA C.A.\nTotal 1.500,00');

    expect(result.proposal!.currencyId, 'USD');
    expect(result.currencyAmbiguous, isTrue);
  });

  test('a currency that is not the printed one is marked', () async {
    expect((await extract({'currencyCode': 'USD'})).currencyAmbiguous, isTrue);
    expect((await extract({'currencyCode': 'VES'})).currencyAmbiguous, isFalse);
  });

  test('reads the values as they are printed', () async {
    final result = await extract({
      'amount': '1.500',
      'date': '21/04/2026 14:32',
    });

    expect(result.proposal!.amount, 1500);
    expect(result.proposal!.date, DateTime(2026, 4, 21, 14, 32));
    expect(result.dateMissing, isFalse);
  });

  test('a date that can not be read is marked', () async {
    expect((await extract({'date': 'ilegible'})).dateMissing, isTrue);
    expect((await extract({'date': null})).dateMissing, isTrue);
  });

  test('the fallback category is valid for the type', () async {
    for (final (type, category) in [
      ('E', kFallbackExpenseCategoryId),
      ('I', kFallbackIncomeCategoryId),
    ]) {
      final result = await extract({'type': type});
      expect(result.proposal!.proposedCategoryId, category);
    }
  });

  test('the prompt tells the format of the values', () async {
    await extract({});

    expect(system, contains('YYYY-MM-DD'));
    expect(system, contains('"expense"'));
  });
}
