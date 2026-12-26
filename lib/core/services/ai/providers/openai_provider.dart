import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nitido/core/services/ai/ai_completion_result.dart';
import 'package:nitido/core/services/ai/ai_provider.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';

/// BYOK provider for OpenAI's hosted chat-completions API.
///
/// Body shape is the canonical OpenAI one — every other "OpenAI-compatible"
/// gateway in the codebase extends this. Authentication is `Bearer <key>`.
class OpenAiProvider extends AiProvider {
  OpenAiProvider({
    required super.apiKey,
    required super.model,
    super.client,
    super.requestTimeout,
  });

  @override
  AiProviderType get type => AiProviderType.openai;

  @override
  Uri uriOf(AiChatRequest request) =>
      Uri.parse('https://api.openai.com/v1/chat/completions');

  @override
  Map<String, String> get authHeaders => {'Authorization': 'Bearer $apiKey'};

  @override
  Map<String, dynamic> bodyOf(AiChatRequest request) => {
    'model': request.model,
    'stream': request.stream,
    'messages': request.messages,
    'temperature': ?request.temperature,
    'max_tokens': ?request.maxTokens,
    if (request.tools.isNotEmpty) ...{
      'tools': request.tools,
      'tool_choice': request.toolChoice,
    },
  };

  @override
  AiCompletionResult readAnswer(Map<String, dynamic> json) {
    final choice = (json['choices'] as List).first as Map;
    final message = choice['message'] as Map;
    final calls = [
      for (final call in message['tool_calls'] as List? ?? const [])
        _ToolCallAccumulator()..add(call as Map),
    ];

    return _resultOf(
      content: message['content'] as String?,
      calls: calls,
      finishReason: choice['finish_reason'] as String?,
    );
  }

  /// With a stream, the text arrives as `delta.content` pieces, and each tool
  /// call as `delta.tool_calls` fragments with the same index: the first one has
  /// the id and the name, and the following ones append `function.arguments`.
  @override
  Future<AiCompletionResult> readResponse(
    Stream<List<int>> body,
    void Function(String chunk)? onTextChunk,
  ) async {
    if (onTextChunk == null) return super.readResponse(body, null);

    final content = StringBuffer();
    final calls = <int, _ToolCallAccumulator>{};
    String? finishReason;

    await for (final line
        in body.transform(utf8.decoder).transform(const LineSplitter())) {
      if (!line.startsWith('data:')) continue;

      final Object? data;
      try {
        // '[DONE]' is not a JSON object either
        data = jsonDecode(line.substring('data:'.length));
      } on FormatException {
        continue;
      }

      final choices = data is Map ? data['choices'] : null;
      final choice = choices is List ? choices.firstOrNull : null;
      if (choice is! Map) continue;

      if (choice['finish_reason'] case final String reason
          when reason.isNotEmpty) {
        finishReason = reason;
      }

      final delta = choice['delta'];
      if (delta is! Map) continue;

      if (delta['content'] case final String piece when piece.isNotEmpty) {
        content.write(piece);
        onTextChunk(piece);
      }

      if (delta['tool_calls'] case final List fragments) {
        for (final (position, fragment) in fragments.indexed) {
          if (fragment is! Map) continue;

          // Some gateways leave the index out
          final index = fragment['index'] as int? ?? position;
          calls.putIfAbsent(index, _ToolCallAccumulator.new).add(fragment);
        }
      }
    }

    return _resultOf(
      content: content.toString(),
      calls: [for (final index in calls.keys.toList()..sort()) calls[index]!],
      finishReason: finishReason,
    );
  }

  /// OpenAI finishes with 'stop' when the request forces a tool, and other
  /// providers do not say why they finish, so a call counts unless it was cut.
  AiCompletionResult _resultOf({
    required String? content,
    required List<_ToolCallAccumulator> calls,
    required String? finishReason,
  }) {
    final toolCalls = [
      for (final call in calls)
        if (call.name.isNotEmpty) call.toToolCall(),
    ];

    return AiCompletionResult(
      content: content == null || content.trim().isEmpty ? null : content,
      toolCalls: finishReason == 'length' ? const [] : toolCalls,
      finishReason: finishReason != 'length' && toolCalls.isNotEmpty
          ? AiCompletionFinishReason.toolCalls
          : AiCompletionFinishReason.stop,
    );
  }
}

/// One tool call that arrives in one or more fragments.
class _ToolCallAccumulator {
  String? id;
  String name = '';
  final _arguments = StringBuffer();

  void add(Map fragment) {
    if (fragment['id'] case final String value when value.isNotEmpty) {
      id = value;
    }

    final function = fragment['function'];
    if (function is! Map) return;

    if (function['name'] case final String name when name.isNotEmpty) {
      this.name = name;
    }

    // Some gateways decode the arguments
    switch (function['arguments']) {
      case final String arguments:
        _arguments.write(arguments);
      case final Map arguments:
        _arguments.write(jsonEncode(arguments));
    }
  }

  AiToolCall toToolCall() {
    // A tool without parameters may come without arguments
    final arguments = _arguments.isEmpty ? '{}' : _arguments.toString();

    var isValid = true;
    try {
      jsonDecode(arguments);
    } on FormatException {
      debugPrint('OpenAiProvider tool="$name" has invalid arguments');
      isValid = false;
    }

    return AiToolCall(
      id: id ?? newToolCallId(),
      name: name,
      argumentsJson: arguments,
      hasInvalidArguments: !isValid,
    );
  }
}
