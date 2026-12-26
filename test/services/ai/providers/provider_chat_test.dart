import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nitido/core/services/ai/ai_completion_result.dart';
import 'package:nitido/core/services/ai/ai_provider.dart';
import 'package:nitido/core/services/ai/providers/anthropic_provider.dart';
import 'package:nitido/core/services/ai/providers/gemini_provider.dart';
import 'package:nitido/core/services/ai/providers/nexus_provider.dart';
import 'package:nitido/core/services/ai/providers/openai_provider.dart';

import '../../../support/ai_gateway.dart';

const _tools = [
  {
    'type': 'function',
    'function': {
      'name': 'get_balance',
      'description': 'Balance',
      'parameters': {
        'type': 'object',
        'additionalProperties': false,
        'properties': {
          'accountId': {'type': 'string', 'default': 'x'},
        },
      },
    },
  },
];

/// A turn with two tool calls and their results.
const _conversation = <Map<String, dynamic>>[
  {'role': 'system', 'content': 'You are an assistant'},
  {'role': 'user', 'content': 'How much do I have?'},
  {
    'role': 'assistant',
    'content': '',
    'tool_calls': [
      {
        'id': 'c1',
        'type': 'function',
        'function': {'name': 'get_balance', 'arguments': '{"accountId":"a"}'},
      },
      {
        'id': 'c2',
        'type': 'function',
        'function': {'name': 'get_balance', 'arguments': '{}'},
      },
    ],
  },
  {'role': 'tool', 'tool_call_id': 'c1', 'content': '{"balance":1}'},
  {'role': 'tool', 'tool_call_id': 'c2', 'content': '{"balance":2}'},
];

const _hello = <Map<String, dynamic>>[
  {'role': 'user', 'content': 'hello'},
];

void main() {
  late http.Request sent;

  http.Client replying(Object body, [int status = 200]) =>
      MockClient((request) async {
        sent = request;
        return http.Response.bytes(
          utf8.encode(body is String ? body : jsonEncode(body)),
          status,
        );
      });

  Map<String, dynamic> sentBody() =>
      jsonDecode(sent.body) as Map<String, dynamic>;

  List<AiProvider> everyProvider(http.Client client) => [
    NexusProvider(apiKey: 'SECRET', client: client),
    OpenAiProvider(apiKey: 'SECRET', model: 'gpt-4o', client: client),
    AnthropicProvider(
      apiKey: 'SECRET',
      model: 'claude-haiku-4-5',
      client: client,
    ),
    GeminiProvider(apiKey: 'SECRET', model: 'gemini-2.5-flash', client: client),
  ];

  group('every provider', () {
    test('tells the reason of an error', () async {
      for (final (status, code) in [
        (401, 'http_401'),
        (403, 'http_403'),
        (429, 'http_429'),
        (500, 'http_500'),
        (503, 'gateway_unavailable'),
      ]) {
        for (final provider in everyProvider(replying('{}', status))) {
          final result = await provider.chat(messages: _hello);

          expect(result.finishReason, AiCompletionFinishReason.error);
          expect(result.error, code, reason: provider.type.name);
        }
      }
    });

    test('an answer that is not the expected one is an error', () async {
      for (final provider in everyProvider(replying('<html>'))) {
        expect(
          (await provider.chat(messages: _hello)).error,
          'invalid_response',
          reason: provider.type.name,
        );
      }
    });

    test('never shows the key, nor when there is no connection', () async {
      final logs = <String?>[];
      final realDebugPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) => logs.add(message);
      addTearDown(() => debugPrint = realDebugPrint);

      final client = MockClient(
        (request) => throw http.ClientException('No host', request.url),
      );
      for (final provider in everyProvider(client)) {
        final error = await provider.testConnection();
        final result = await provider.chat(messages: _hello);

        expect(error, isNot(contains('SECRET')));
        expect(result.error, 'network_error');
      }
      expect(logs, isNotEmpty);
      expect(logs.join(), isNot(contains('SECRET')));
    });

    test('never has the key in the URL', () async {
      for (final provider in everyProvider(replying('{}'))) {
        await provider.chat(messages: _hello);

        expect('${sent.url}', isNot(contains('SECRET')));
        expect(sent.headers.values.join(), contains('SECRET'));
      }
    });

    test('without a key it does not send anything', () async {
      final client = MockClient((_) => fail('It was sent'));

      expect(
        (await NexusProvider(
          apiKey: ' ',
          client: client,
        ).chat(messages: _hello)).error,
        'missing_api_key',
      );
    });
  });

  group('OpenAI-compatible', () {
    Future<AiCompletionResult> chat(
      Stream<String> body, {
      Duration timeout = const Duration(seconds: 5),
      List<String>? chunks,
    }) =>
        OpenAiProvider(
          apiKey: 'k',
          model: 'gpt-4o',
          client: MockClient.streaming(
            (_, _) async => http.StreamedResponse(body.map(utf8.encode), 200),
          ),
        ).chat(
          messages: _hello,
          tools: _tools,
          timeout: timeout,
          onTextChunk: (chunk) => chunks?.add(chunk),
        );

    const call = (id: 'c1', name: 'get_balance', args: {'accountId': 'a'});

    // OpenAI finishes with 'stop' when `tool_choice` forces a tool
    for (final reason in ['tool_calls', 'stop', 'function_call', null]) {
      test('a whole call counts with finish_reason "$reason"', () async {
        final result = await chat(
          Stream.value(sseToolCalls([call], finishReason: reason)),
        );

        expect(result.finishReason, AiCompletionFinishReason.toolCalls);
        expect(result.toolCalls.single.id, 'c1');
        expect(result.toolCalls.single.argumentsJson, '{"accountId":"a"}');
      });
    }

    test('a call that was cut is not run', () async {
      final result = await chat(
        Stream.value(sseToolCalls([call], finishReason: 'length')),
      );

      expect(result.toolCalls, isEmpty);
    });

    test('joins the pieces of the text and of the calls', () async {
      Map<String, dynamic> piece(Map<String, dynamic> fragment) => {
        'delta': {
          'content': 'a',
          'tool_calls': [
            {'index': 0, ...fragment},
          ],
        },
      };
      final chunks = <String>[];

      final result = await chat(
        Stream.fromIterable([
          sse(
            piece({
              'id': 'c1',
              'function': {'name': 'get_balance', 'arguments': '{"accou'},
            }),
          ),
          sse(
            piece({
              'function': {'arguments': 'ntId":"a"}'},
            }),
          ),
        ]),
        chunks: chunks,
      );

      expect(chunks, ['a', 'a']);
      expect(result.content, 'aa');
      expect(result.toolCalls.single.argumentsJson, '{"accountId":"a"}');
    });

    test('gives up when the connection goes silent', () async {
      final body = StreamController<String>()..add(sseText('Hello'));
      addTearDown(() => unawaited(body.close()));

      final result = await chat(
        body.stream,
        timeout: const Duration(milliseconds: 200),
      ).timeout(const Duration(seconds: 3));

      expect(result.error, 'timeout');
    });

    test('does not cut a slow answer', () async {
      Stream<String> slow() async* {
        for (var i = 0; i < 6; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          yield sseText('$i');
        }
      }

      final result = await chat(
        slow(),
        timeout: const Duration(milliseconds: 400),
      );

      expect(result.content, '012345');
    });

    test('Nexus talks to the server of the user, for real', () async {
      final overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = overrides);

      final requests = <(String, String?)>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        requests.add((
          request.uri.path,
          request.headers.value('authorization'),
        ));
        await request.drain<void>();
        request.response.write(sseText('hola'));
        await request.response.close();
      });

      final result = await NexusProvider(
        apiKey: 'k',
        baseUrl: 'http://127.0.0.1:${server.port}/',
      ).chat(messages: _hello, onTextChunk: (_) {});

      expect(result.content, 'hola');
      expect(requests, [('/v1/chat/completions', 'Bearer k')]);
    });

    test('nothing is sent to a server without encryption', () async {
      var requests = 0;
      final result = await NexusProvider(
        apiKey: 'k',
        baseUrl: 'http://ai.example.com',
        client: MockClient((_) async {
          requests++;
          return http.Response('{}', 200);
        }),
      ).chat(messages: _hello);

      expect(result.error, 'insecure_address');
      expect(requests, 0);
    });

    test('the server of the user has to be https, or the phone itself', () {
      String? of(String typed) => NexusProvider.addressOf(typed);

      expect(of('ai.example.com'), 'https://ai.example.com');
      expect(of('https://ai.example.com/v2/'), 'https://ai.example.com/v2/');
      expect(of('http://localhost:8080'), 'http://localhost:8080');
      expect(of('http://[::1]:8080'), 'http://[::1]:8080');
      expect(of('http://192.168.0.2:8080'), isNull);
      expect(of('http://ai.example.com'), isNull);
      expect(of('ftp://ai.example.com'), isNull);
      expect(of('https://'), isNull);
    });
  });

  group('Anthropic', () {
    AnthropicProvider provider(Object reply, [String? model]) =>
        AnthropicProvider(
          apiKey: 'k',
          model: model ?? 'claude-haiku-4-5',
          client: replying(reply),
        );

    test('translates the tools, the calls and their results', () async {
      await provider({'content': <Object>[]}).chat(
        messages: _conversation,
        tools: _tools,
        toolChoice: const {
          'type': 'function',
          'function': {'name': 'get_balance'},
        },
      );

      final body = sentBody();
      expect(body['system'], 'You are an assistant');
      expect(body['tools'][0]['name'], 'get_balance');
      expect(body['tools'][0]['input_schema']['type'], 'object');
      expect(body['tool_choice'], {'type': 'tool', 'name': 'get_balance'});

      final messages = body['messages'] as List;
      expect(messages.map((m) => (m as Map)['role']), [
        'user',
        'assistant',
        'user',
      ]);
      expect(messages[1]['content'], [
        {
          'type': 'tool_use',
          'id': 'c1',
          'name': 'get_balance',
          'input': {'accountId': 'a'},
        },
        {
          'type': 'tool_use',
          'id': 'c2',
          'name': 'get_balance',
          'input': <String, dynamic>{},
        },
      ]);
      expect((messages[2]['content'] as List).map((r) => r['tool_use_id']), [
        'c1',
        'c2',
      ]);
    });

    const answer = [
      {'type': 'text', 'text': 'Let me see'},
      {
        'type': 'tool_use',
        'id': 'c1',
        'name': 'get_balance',
        'input': {'accountId': 'a'},
      },
    ];

    test('reads the calls, but not when they were cut', () async {
      final result = await provider({
        'content': answer,
        'stop_reason': 'tool_use',
      }).chat(messages: _hello, tools: _tools);

      expect(result.finishReason, AiCompletionFinishReason.toolCalls);
      expect(result.content, 'Let me see');
      expect(result.toolCalls.single.argumentsJson, '{"accountId":"a"}');

      final cut = await provider({
        'content': answer,
        'stop_reason': 'max_tokens',
      }).chat(messages: _hello, tools: _tools);
      expect(cut.toolCalls, isEmpty);
    });

    test('only sends the temperature to the models that take it', () async {
      Future<bool> hasTemperature(String model) async {
        await provider({
          'content': <Object>[],
        }, model).chat(messages: _hello, temperature: 0.1);
        return sentBody().containsKey('temperature');
      }

      expect(await hasTemperature('claude-haiku-4-5'), isTrue);
      expect(await hasTemperature('claude-sonnet-4-6'), isTrue);
      expect(await hasTemperature('claude-opus-4-7'), isFalse);
      expect(await hasTemperature('claude-of-the-future'), isFalse);
    });

    test('sends the images with their type', () async {
      final text =
          await provider({
            'content': [
              {'type': 'text', 'text': ' {} '},
            ],
          }).completeMultimodal(
            systemPrompt: 'Read it',
            userPrompt: 'Here',
            imageBase64: 'iVBORw0KGgoAAAA=',
          );

      expect(text, '{}');
      expect(sentBody()['messages'][0]['content'][1], {
        'type': 'image',
        'source': {
          'type': 'base64',
          'media_type': 'image/png',
          'data': 'iVBORw0KGgoAAAA=',
        },
      });
    });
  });

  group('Gemini', () {
    GeminiProvider provider(Object reply, [int status = 200]) => GeminiProvider(
      apiKey: 'k',
      model: 'gemini-2.5-flash',
      client: replying(reply, status),
    );

    test('translates the tools, the calls and their results', () async {
      await provider({
        'candidates': [<String, dynamic>{}],
      }).chat(
        messages: _conversation,
        tools: _tools,
        toolChoice: const {
          'type': 'function',
          'function': {'name': 'get_balance'},
        },
      );

      final body = sentBody();
      expect(body['tools'][0]['functionDeclarations'][0], {
        'name': 'get_balance',
        'description': 'Balance',
        'parameters': {
          'type': 'object',
          'properties': {
            'accountId': {'type': 'string'},
          },
        },
      });
      expect(body['toolConfig']['functionCallingConfig'], {
        'mode': 'ANY',
        'allowedFunctionNames': ['get_balance'],
      });
      expect((body['contents'] as List).skip(1), [
        {
          'role': 'model',
          'parts': [
            {
              'functionCall': {
                'name': 'get_balance',
                'args': {'accountId': 'a'},
              },
            },
            {
              'functionCall': {
                'name': 'get_balance',
                'args': <String, dynamic>{},
              },
            },
          ],
        },
        {
          'role': 'user',
          'parts': [
            for (final balance in [1, 2])
              {
                'functionResponse': {
                  'name': 'get_balance',
                  'response': {'balance': balance},
                },
              },
          ],
        },
      ]);
    });

    test('reads the calls, each one with its id', () async {
      final result = await provider({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'hmm', 'thought': true},
                for (final id in ['a', 'b'])
                  {
                    'functionCall': {
                      'name': 'get_balance',
                      'args': {'accountId': id},
                    },
                  },
              ],
            },
            'finishReason': 'STOP',
          },
        ],
      }).chat(messages: _hello, tools: _tools);

      expect(result.finishReason, AiCompletionFinishReason.toolCalls);
      expect(result.content, isNull);
      expect(result.toolCalls.map((c) => c.id).toSet(), hasLength(2));
      expect(result.toolCalls.last.argumentsJson, '{"accountId":"b"}');
    });

    test('a wrong key is not a wrong request', () async {
      final result = await provider(
        '{"error": {"details": [{"reason": "API_KEY_INVALID"}]}}',
        400,
      ).chat(messages: _hello);

      expect(result.error, 'http_401');
    });

    test('sends the images', () async {
      await provider({
        'candidates': [<String, dynamic>{}],
      }).completeMultimodal(
        systemPrompt: 'Read it',
        userPrompt: 'Here',
        imageBase64: 'AAAA',
      );

      expect(sentBody()['contents'][0]['parts'], [
        {'text': 'Here'},
        {
          'inlineData': {'mimeType': 'image/jpeg', 'data': 'AAAA'},
        },
      ]);
    });
  });
}
