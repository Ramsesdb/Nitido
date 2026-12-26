import 'dart:convert';

import 'package:nitido/core/services/ai/ai_completion_result.dart';
import 'package:nitido/core/services/ai/ai_provider.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';

/// BYOK provider for Anthropic's `/v1/messages` endpoint.
///
/// Anthropic's API differs from OpenAI in these ways:
///   1. Authentication uses the `x-api-key` header (no Bearer prefix) plus
///      a mandatory `anthropic-version` header.
///   2. System prompts are NOT part of the messages list — they are passed
///      as a top-level `system` field. We extract every `role: 'system'`
///      entry from the input, concatenate their `content` with newlines,
///      and forward the rest as `messages`.
///   3. The calls to the tools and their results are blocks of the messages,
///      and all the results of a turn go in a single user message.
///
/// `max_tokens` is REQUIRED by the Anthropic API. When the caller does not
/// specify a value we fall back to `1024`.
class AnthropicProvider extends AiProvider {
  AnthropicProvider({
    required super.apiKey,
    required super.model,
    super.client,
    super.requestTimeout,
  });

  static const int _defaultMaxTokens = 1024;

  /// The newer models answer with an error to a `temperature`. It is the
  /// version of the API that these ones still accept it in.
  static const _apiVersion = '2023-06-01';
  static const _modelsWithTemperature = {
    'claude-haiku-4-5',
    'claude-sonnet-4-6',
  };

  @override
  AiProviderType get type => AiProviderType.anthropic;

  @override
  Uri uriOf(AiChatRequest request) =>
      Uri.parse('https://api.anthropic.com/v1/messages');

  @override
  Map<String, String> get authHeaders => {
    'x-api-key': apiKey,
    'anthropic-version': _apiVersion,
  };

  @override
  Map<String, dynamic> bodyOf(AiChatRequest request) {
    final system = [
      for (final message in request.messages)
        if (message['role'] == 'system') message['content'],
    ];

    return {
      'model': request.model,
      'max_tokens': request.maxTokens ?? _defaultMaxTokens,
      if (system.isNotEmpty) 'system': system.join('\n'),
      'messages': _translateMessages(request.messages),
      if (_modelsWithTemperature.contains(request.model))
        'temperature': ?request.temperature,
      if (request.tools.isNotEmpty) ...{
        'tools': [
          for (final {'function': Map function} in request.tools)
            {
              'name': function['name'],
              'description': function['description'],
              'input_schema': function['parameters'],
            },
        ],
        'tool_choice': switch (request.toolChoice) {
          {'function': {'name': final name}} => {'type': 'tool', 'name': name},
          'required' => {'type': 'any'},
          'none' => {'type': 'none'},
          _ => {'type': 'auto'},
        },
      },
    };
  }

  static List<Map<String, dynamic>> _translateMessages(
    List<Map<String, dynamic>> messages,
  ) {
    final result = <Map<String, dynamic>>[];
    List<Object>? toolResults;

    for (final message in messages) {
      final role = message['role'];

      if (role == 'tool') {
        if (toolResults == null) {
          toolResults = [];
          result.add({'role': 'user', 'content': toolResults});
        }
        toolResults.add({
          'type': 'tool_result',
          'tool_use_id': message['tool_call_id'],
          'content': message['content'],
        });
        continue;
      }
      if (role != 'user' && role != 'assistant') continue;

      toolResults = null;
      final content = message['content'];
      final calls = message['tool_calls'];

      result.add({
        'role': role,
        'content': switch (content) {
          _ when calls is List => [
            // An empty text is an error
            if (content is String && content.trim().isNotEmpty)
              {'type': 'text', 'text': content},
            for (final {'id': id, 'function': Map function} in calls)
              {
                'type': 'tool_use',
                'id': id,
                'name': function['name'],
                'input': decodeToolArguments(function['arguments']),
              },
          ],
          List() => [
            for (final part in content)
              switch (part) {
                {'image_url': {'url': final String url}} => {
                  'type': 'image',
                  'source': {
                    'type': 'base64',
                    'media_type': UriData.parse(url).mimeType,
                    'data': url.substring(url.indexOf(',') + 1),
                  },
                },
                _ => part,
              },
          ],
          _ => content,
        },
      });
    }

    return result;
  }

  @override
  AiCompletionResult readAnswer(Map<String, dynamic> json) {
    final blocks = (json['content'] as List).cast<Map>();

    // The thinking blocks do not have a text
    final text = [
      for (final block in blocks)
        if (block['text'] case final String text) text,
    ].join('\n');

    // Any other reason means that the call may be incomplete
    final toolCalls = [
      if (json['stop_reason'] == 'tool_use')
        for (final block in blocks)
          if (block['type'] == 'tool_use')
            AiToolCall(
              id: block['id'] as String,
              name: block['name'] as String,
              argumentsJson: jsonEncode(block['input'] ?? const {}),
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
