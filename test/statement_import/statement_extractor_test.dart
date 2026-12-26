import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/ai/nexus_ai_service.dart';
import 'package:nitido/core/services/statement_import/models/extracted_row.dart';
import 'package:nitido/core/services/statement_import/statement_extractor_service.dart';

Map<String, Object?> _movement(
  int i, {
  String? date = '2026-04-10',
  double confidence = 0.9,
}) => {
  'amount': 100 + i,
  'kind': 'expense',
  'date_hint': date,
  'time_hint': null,
  'description': 'PAGO MOVIL $i',
  'confidence': confidence,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final prompts = <String>[];
  var isIncomplete = false;
  var repeated = 0;

  setUp(() {
    prompts.clear();
    isIncomplete = false;
    repeated = 0;
    appStateSettings[SettingKey.nexusAiEnabled] = '1';
  });
  tearDown(appStateSettings.clear);

  /// [answer] gets the prompt and the number of the call
  Future<List<ExtractedRow>> extract(
    FutureOr<String?> Function(String prompt, int call) answer, {
    DateTime? on,
    bool Function()? isCancelled,
  }) =>
      StatementExtractorService(
        multimodalComplete:
            ({
              required systemPrompt,
              required userPrompt,
              required imageBase64,
              double temperature = 0,
              int maxTokens = 0,
            }) async {
              prompts.add(userPrompt);
              return answer(userPrompt, prompts.length);
            },
      ).extractFromImage(
        imageBase64: '',
        pivotDate: on ?? DateTime(2026, 12, 26),
        onIncomplete: () => isIncomplete = true,
        onRepeated: (count) => repeated += count,
        isCancelled: isCancelled,
      );

  /// An AI that follows the instructions with a statement of [total] rows
  String page(String prompt, int total) {
    int read(String pattern) =>
        int.parse(RegExp(pattern).firstMatch(prompt)?.group(1) ?? '0');

    final from = read(r'primeros (\d+) movimientos\. El último');
    final limit = read(r'como máximo (?:los primeros|los) (\d+)');
    final to = (from + limit).clamp(0, total);

    return jsonEncode({
      'transactions': [for (var i = from; i < to; i++) _movement(i)],
      'more': to < total,
    });
  }

  group('long statements', () {
    test('are read in parts', () async {
      final rows = await extract((prompt, _) => page(prompt, 47));

      expect(rows.map((r) => r.amount), [for (var i = 0; i < 47; i++) 100 + i]);
      expect(prompts, hasLength(4));
      expect(isIncomplete, isFalse);
    });

    test('are read in smaller parts when the AI is slow', () async {
      final rows = await extract(
        (prompt, _) => prompt.contains(' 15 ')
            ? throw TimeoutException('slow')
            : page(prompt, 20),
      );

      expect(rows, hasLength(20));
      expect(isIncomplete, isFalse);
    });

    test('keep what was read if the AI stops answering', () async {
      final rows = await extract(
        (prompt, call) => call == 1 ? page(prompt, 40) : null,
      );

      expect(rows, hasLength(15));
      expect(isIncomplete, isTrue);
    });

    test('go on after an answer that was cut', () async {
      final rows = await extract((prompt, call) {
        final answer = page(prompt, 12);
        return call == 1 ? answer.substring(0, answer.length ~/ 2) : answer;
      });

      expect(rows.map((r) => r.amount), [for (var i = 0; i < 12; i++) 100 + i]);
      expect(isIncomplete, isFalse);
    });

    test('are not duplicated if the AI starts again', () async {
      final rows = await extract(
        (_, call) => jsonEncode({
          'transactions': [
            for (var i = 0; i < 15; i++)
              _movement(i, confidence: 0.9 + call / 1000),
          ],
          'more': true,
        }),
      );

      expect(rows, hasLength(15));
      expect(prompts, hasLength(2));
      expect(isIncomplete, isTrue);
    });

    for (final overlap in [1, 3]) {
      test('leave out the last $overlap when they are repeated', () async {
        final rows = await extract((_, call) {
          final first = call == 1 ? 0 : 15 - overlap;
          return jsonEncode({
            'transactions': [
              for (var i = first; i < (call == 1 ? 15 : 20); i++)
                {
                  ..._movement(i, confidence: 1 / call),
                  if (call == 2) 'description': ' Pago  movil $i',
                },
            ],
            'more': call == 1,
          });
        });

        expect(rows.map((r) => r.amount), [
          for (var i = 0; i < 20; i++) 100 + i,
        ]);
        expect(repeated, overlap);
        expect(isIncomplete, isFalse);
      });
    }

    test('are not duplicated if the AI goes back some rows', () async {
      final rows = await extract((prompt, call) {
        return call < 3
            ? page(prompt, 30 + 10)
            : jsonEncode({
                'transactions': [for (var i = 5; i < 20; i++) _movement(i)],
                'more': true,
              });
      });

      expect(rows, hasLength(30));
      expect(isIncomplete, isTrue);
    });

    test('keep a movement equal to an older one', () async {
      final rows = await extract(
        (_, call) => jsonEncode({
          'transactions': call == 1
              ? [for (var i = 0; i < 15; i++) _movement(i)]
              : [_movement(3), _movement(4)],
          'more': call == 1,
        }),
      );

      expect(rows, hasLength(17));
      expect(repeated, 0);
      expect(isIncomplete, isFalse);
    });

    test('are not sent anymore once the user cancels', () async {
      await extract(
        (prompt, _) => page(prompt, 90),
        isCancelled: () => prompts.length == 2,
      );

      expect(prompts, hasLength(2));
    });
  });

  test('keeps the movements repeated in the statement', () async {
    final rows = await extract(
      (_, _) => jsonEncode({
        'transactions': [_movement(1), _movement(1), _movement(1)],
        'more': false,
      }),
    );

    expect(rows, hasLength(3));
  });

  test('asks again when the answer is not a JSON', () async {
    final rows = await extract(
      (prompt, call) =>
          call == 1 ? 'Lo siento' : '```json\n${page(prompt, 2)}\n```',
    );

    expect(rows, hasLength(2));
    await expectLater(
      extract((_, _) => 'Lo siento'),
      throwsA(isA<StatementExtractorException>()),
    );
  });

  test('reads the amounts written as text', () async {
    final rows = await extract(
      (_, _) => jsonEncode({
        'transactions': [
          {..._movement(1), 'amount': '1.500'},
          {..._movement(1), 'amount': '?'},
        ],
        'more': false,
      }),
    );

    expect(rows.single.amount, 1500);
    expect(isIncomplete, isTrue);
  });

  group('dates', () {
    Future<(DateTime, bool)> read(String? date, DateTime on) async {
      final row = (await extract(
        (_, _) => jsonEncode({
          'transactions': [_movement(1, date: date)],
          'more': false,
        }),
        on: on,
      )).single;
      return (row.date, row.isDateUnknown);
    }

    test('have the day of the capture as a reference', () async {
      final day = DateTime(2026, 12, 26);

      expect(await read('HOY', day), (day, false));
      expect(prompts.single, contains('2026-12-26'));
      expect(await read('AYER', day), (DateTime(2026, 12, 25), false));
      expect(await read('10/04/2026', day), (DateTime(2026, 4, 10), false));
      expect(await read('10/04', day), (DateTime(2026, 4, 10), false));
      expect(await read('28/12', DateTime(2027, 1, 5)), (
        DateTime(2026, 12, 28),
        false,
      ));
    });

    test('are marked when they are not reliable', () async {
      final day = DateTime(2026, 12, 26);

      for (final date in [null, 'ilegible', '31/04/2026', '2027-02-01']) {
        expect(await read(date, day), (day, true), reason: date);
      }
    });
  });

  group('privacy', () {
    var requests = 0;

    setUp(() => requests = 0);

    setUpAll(() {
      // Its HTTP client is created the first time that it is used
      http.runWithClient(
        () => NexusAiService.instance,
        () => MockClient((_) async {
          requests++;
          return http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': '{"transactions":[],"more":false}'},
                },
              ],
            }),
            200,
          );
        }),
      );
    });

    Future<void> send() => StatementExtractorService().extractFromImage(
      imageBase64: '',
      pivotDate: DateTime(2026, 12, 26),
    );

    test('nothing is sent with the AI off', () async {
      FlutterSecureStorage.setMockInitialValues({
        'ai_credentials_nexus': jsonEncode({'apiKey': 'k'}),
      });
      await send();
      expect(requests, 1);

      for (final value in ['0', null]) {
        appStateSettings[SettingKey.nexusAiEnabled] = value;
        await expectLater(
          send(),
          throwsA(isA<StatementAiUnavailableException>()),
        );
      }
      expect(requests, 1);
    });

    test('the missing key is not taken as a reading error', () async {
      FlutterSecureStorage.setMockInitialValues({});

      await expectLater(
        send(),
        throwsA(isA<StatementAiUnavailableException>()),
      );
      expect(requests, 0);
    });
  });
}
