import 'dart:convert';

import 'package:nitido/core/services/ai/ai_completion_result.dart';
import 'package:nitido/core/services/ai/ai_provider.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';

/// BYOK provider for Google's Gemini `generateContent` API.
///
/// Differences from OpenAI:
///   1. The API key travels in the `x-goog-api-key` header. The API also takes
///      it in the query string, but then it would appear in the network errors.
///   2. The endpoint embeds the model id in the path
///      (`/models/<model>:generateContent`).
///   3. System prompts go in `systemInstruction.parts[*].text` and are kept
///      out of the `contents[]` list. Roles for `contents[]` are `user` and
///      `model` (NOT `assistant`).
///   4. Sampling parameters live under `generationConfig`.
///   5. The results of the tools say the name of the tool instead of an id.
class GeminiProvider extends AiProvider {
  GeminiProvider({
    required super.apiKey,
    required super.model,
    super.client,
    super.requestTimeout,
  });

  @override
  AiProviderType get type => AiProviderType.gemini;

  @override
  Uri uriOf(AiChatRequest request) => Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/models/'
    '${request.model}:generateContent',
  );

  @override
  Map<String, String> get authHeaders => {'x-goog-api-key': apiKey};

  /// A wrong key is a 400, like a wrong request.
  @override
  String errorCodeOf(int status, String body) =>
      body.contains('API_KEY_INVALID')
      ? 'http_401'
      : super.errorCodeOf(status, body);

  @override
  Map<String, dynamic> bodyOf(AiChatRequest request) {
    final system = [
      for (final message in request.messages)
        if (message['role'] == 'system') message['content'],
    ];
    // Without a limit, the thoughts of the model use up the tokens of a short
    // answer. The Pro model can not stop thinking.
    final thinkingTokens = switch (request.model) {
      _ when request.maxTokens == null => null,
      'gemini-2.5-flash' => 0,
      'gemini-2.5-pro' => 128,
      _ => null,
    };
    final generationConfig = {
      'temperature': ?request.temperature,
      if (request.maxTokens case final maxTokens?)
        'maxOutputTokens': maxTokens + (thinkingTokens ?? 0),
      if (thinkingTokens != null)
        'thinkingConfig': {'thinkingBudget': thinkingTokens},
    };

    return {
      'contents': _translateMessages(request.messages),
      if (system.isNotEmpty)
        'systemInstruction': {
          'parts': [
            {'text': system.join('\n')},
          ],
        },
      if (generationConfig.isNotEmpty) 'generationConfig': generationConfig,
      if (request.tools.isNotEmpty) ...{
        'tools': [
          {
            'functionDeclarations': [
              for (final {'function': Map function} in request.tools)
                {
                  'name': function['name'],
                  'description': function['description'],
                  'parameters': _translateSchema(function['parameters']),
                },
            ],
          },
        ],
        'toolConfig': {
          'functionCallingConfig': switch (request.toolChoice) {
            {'function': {'name': final name}} => {
              'mode': 'ANY',
              'allowedFunctionNames': [name],
            },
            'required' => {'mode': 'ANY'},
            'none' => {'mode': 'NONE'},
            _ => {'mode': 'AUTO'},
          },
        },
      },
    };
  }

  /// Gemini rejects the schemas with fields that it does not know.
  static Object? _translateSchema(Object? schema) => switch (schema) {
    Map() => {
      for (final MapEntry(:key, :value) in schema.entries)
        if (key != 'additionalProperties' && key != 'default')
          key: _translateSchema(value),
    },
    List() => schema.map(_translateSchema).toList(),
    _ => schema,
  };

  static List<Map<String, dynamic>> _translateMessages(
    List<Map<String, dynamic>> messages,
  ) {
    final result = <Map<String, dynamic>>[];
    final toolNames = <Object?, Object?>{};
    List<Object>? toolResults;

    for (final message in messages) {
      final role = message['role'];
      final content = message['content'];
      if (role == 'system') continue;

      if (role == 'tool') {
        if (toolResults == null) {
          toolResults = [];
          result.add({'role': 'user', 'parts': toolResults});
        }
        toolResults.add({
          'functionResponse': {
            'name': toolNames[message['tool_call_id']],
            'response': decodeToolArguments(content),
          },
        });
        continue;
      }

      toolResults = null;
      final calls = message['tool_calls'] as List? ?? const [];
      for (final {'id': id, 'function': Map function} in calls) {
        toolNames[id] = function['name'];
      }

      result.add({
        'role': role == 'assistant' ? 'model' : 'user',
        'parts': [
          if (content is List)
            for (final part in content)
              switch (part) {
                {'image_url': {'url': final String url}} => {
                  'inlineData': {
                    'mimeType': UriData.parse(url).mimeType,
                    'data': url.substring(url.indexOf(',') + 1),
                  },
                },
                _ => {'text': (part as Map)['text']},
              }
          else if (calls.isEmpty || (content is String && content.isNotEmpty))
            {'text': content ?? ''},
          for (final {'function': Map function} in calls)
            {
              'functionCall': {
                'name': function['name'],
                'args': decodeToolArguments(function['arguments']),
              },
            },
        ],
      });
    }

    return result;
  }

  @override
  AiCompletionResult readAnswer(Map<String, dynamic> json) {
    final candidate = (json['candidates'] as List).first as Map;

    // There are no parts if the answer was cut before the first one
    final parts =
        ((candidate['content'] as Map?)?['parts'] as List? ?? const [])
            .cast<Map>();

    final text = [
      for (final part in parts)
        if (part['text'] case final String text when part['thought'] != true)
          text,
    ].join();

    final toolCalls = [
      if (candidate['finishReason'] != 'MAX_TOKENS')
        for (final part in parts)
          if (part['functionCall'] case final Map call)
            AiToolCall(
              id: call['id'] as String? ?? newToolCallId(),
              name: call['name'] as String,
              argumentsJson: jsonEncode(call['args'] ?? const {}),
            ),
    ];

    return AiCompletionResult(
      content: text.trim().isEmpty ? null : text,
      toolCalls: toolCalls,
      finishReason: toolCalls.isEmpty
          ? AiCompletionFinishReason.stop
          : AiCompletionFinishReason.toolCalls,
    );
  }
}
