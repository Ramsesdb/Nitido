import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:nitido/core/services/ai/ai_completion_result.dart';
import 'package:nitido/core/services/ai/ai_error_message.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// What to ask to a provider, in the shape of the OpenAI chat-completions API.
///
/// [messages] may have images (`image_url` parts with a `data:` URL), the
/// `tool_calls` of the assistant and their `role: 'tool'` results. [tools] and
/// [toolChoice] are the ones of that API too.
class AiChatRequest {
  const AiChatRequest({
    required this.model,
    required this.messages,
    this.tools = const [],
    this.toolChoice = 'auto',
    this.temperature,
    this.maxTokens,
    this.stream = false,
  });

  final String model;
  final List<Map<String, dynamic>> messages;
  final List<Map<String, dynamic>> tools;
  final Object toolChoice;
  final double? temperature;
  final int? maxTokens;

  /// Whether the text is wanted while it is being written. The providers that
  /// do not support it give the whole text at once.
  final bool stream;
}

/// Whether what is sent to [uri] goes encrypted, or does not leave the phone.
bool isSafeAiAddress(Uri uri) =>
    uri.scheme == 'https' ||
    uri.scheme == 'http' &&
        (uri.host == 'localhost' ||
            InternetAddress.tryParse(uri.host)?.isLoopback == true);

/// Base of every BYOK provider. It makes the requests, and each provider
/// translates them, and the answers, to its own API.
abstract class AiProvider {
  AiProvider({
    required this.apiKey,
    required this.model,
    http.Client? client,
    this.requestTimeout = const Duration(seconds: 20),
  }) : _client = client ?? http.Client();

  /// Once an answer has started, the longest silence before giving it up
  static const _maxSilence = Duration(seconds: 30);

  final String apiKey;
  final String model;
  final Duration requestTimeout;
  final http.Client _client;

  /// Identifies which provider this is. Mostly used for diagnostics and
  /// error messages.
  AiProviderType get type;

  @protected
  Uri uriOf(AiChatRequest request);

  /// Headers with the key. It must never be in the URL, which is written in the
  /// network errors.
  @protected
  Map<String, String> get authHeaders;

  @protected
  Map<String, dynamic> bodyOf(AiChatRequest request);

  /// Reads an answer that arrived at once.
  @protected
  AiCompletionResult readAnswer(Map<String, dynamic> json);

  /// Reads an answer. [onTextChunk] is only there if a stream was requested.
  @protected
  Future<AiCompletionResult> readResponse(
    Stream<List<int>> body,
    void Function(String chunk)? onTextChunk,
  ) async {
    final result = readAnswer(
      jsonDecode(utf8.decode(await http.ByteStream(body).toBytes()))
          as Map<String, dynamic>,
    );
    if (result.content case final content?) onTextChunk?.call(content);

    return result;
  }

  @protected
  String errorCodeOf(int status, String body) => switch (status) {
    // 529 is Anthropic overloaded
    502 || 503 || 504 || 529 => 'gateway_unavailable',
    _ => 'http_$status',
  };

  /// Sends a conversation. It never throws: a failure is a result with an
  /// `error`, whose codes are the ones of [aiErrorMessage].
  Future<AiCompletionResult> chat({
    required List<Map<String, dynamic>> messages,
    List<Map<String, dynamic>> tools = const [],
    Object toolChoice = 'auto',
    String? model,
    double? temperature,
    int? maxTokens,
    void Function(String chunk)? onTextChunk,
    Duration? timeout,
  }) async {
    if (apiKey.trim().isEmpty) {
      return const AiCompletionResult(
        finishReason: AiCompletionFinishReason.unavailable,
        error: 'missing_api_key',
      );
    }

    final chatRequest = AiChatRequest(
      model: model == null || model.isEmpty ? this.model : model,
      messages: messages,
      tools: tools,
      toolChoice: toolChoice,
      temperature: temperature,
      maxTokens: maxTokens,
      stream: onTextChunk != null,
    );
    final limit = timeout ?? requestTimeout;
    final silenceLimit = limit < _maxSilence ? limit : _maxSilence;
    final startedAt = DateTime.now();

    try {
      final uri = uriOf(chatRequest);
      // The key and the data of the user never cross a network unencrypted
      if (!isSafeAiAddress(uri)) return _error('insecure_address');

      final request = http.Request('POST', uri)
        // The key belongs to this server only
        ..followRedirects = false
        ..headers.addAll({'Content-Type': 'application/json', ...authHeaders})
        ..body = jsonEncode(bodyOf(chatRequest));

      final response = await _client.send(request).timeout(limit);
      final body = response.stream.timeout(silenceLimit);

      debugPrint(
        'AiProvider[${type.name}] status=${response.statusCode} '
        'latencyMs=${DateTime.now().difference(startedAt).inMilliseconds}',
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return _error(
          errorCodeOf(
            response.statusCode,
            await http.ByteStream(
              body,
            ).bytesToString().then((text) => text, onError: (_) => ''),
          ),
        );
      }

      return await readResponse(body, onTextChunk);
    } on TimeoutException {
      return _error('timeout');
    } on http.ClientException {
      return _error('network_error');
    } on IOException {
      return _error('network_error');
    } catch (e, st) {
      // Without the message: it may have the text of the answer
      debugPrint('AiProvider[${type.name}] ${e.runtimeType}\n$st');
      return _error('invalid_response');
    }
  }

  AiCompletionResult _error(String code) {
    debugPrint('AiProvider[${type.name}] error=$code');

    return AiCompletionResult(
      finishReason: AiCompletionFinishReason.error,
      error: code,
    );
  }

  /// Sends [messages] to the provider and returns the assistant text or
  /// `null` on any failure.
  Future<String?> complete({
    required List<Map<String, String>> messages,
    double? temperature,
    int? maxTokens,
    String? model,
  }) async {
    final result = await chat(
      messages: messages,
      temperature: temperature,
      maxTokens: maxTokens,
      model: model,
    );

    return _textOf(result);
  }

  /// Asks something about an image. Returns `null` on any failure but a
  /// timeout, which throws a [TimeoutException].
  Future<String?> completeMultimodal({
    required String systemPrompt,
    required String userPrompt,
    required String imageBase64,
    double? temperature,
    int? maxTokens,
    String? model,
    Duration? timeout,
  }) async {
    final result = await chat(
      messages: [
        {'role': 'system', 'content': systemPrompt},
        {
          'role': 'user',
          'content': [
            {'type': 'text', 'text': userPrompt},
            {
              'type': 'image_url',
              'image_url': {
                'url': 'data:${_mimeTypeOf(imageBase64)};base64,$imageBase64',
              },
            },
          ],
        },
      ],
      temperature: temperature,
      maxTokens: maxTokens,
      model: model,
      timeout: timeout,
    );

    if (result.error == 'timeout') throw TimeoutException('AI provider');

    return _textOf(result);
  }

  String? _textOf(AiCompletionResult result) {
    final text = result.content?.trim() ?? '';

    return result.error != null || text.isEmpty ? null : text;
  }

  /// Anthropic rejects an image that is not of the type that the request says.
  static String _mimeTypeOf(String base64) => switch (base64) {
    _ when base64.startsWith('iVBORw0KGgo') => 'image/png',
    _ when base64.startsWith('UklGR') => 'image/webp',
    _ when base64.startsWith('R0lGOD') => 'image/gif',
    _ => 'image/jpeg',
  };

  /// Lightweight reachability check. Sends a minimal `ping` prompt, like any
  /// other request, and returns `null` when the API responded successfully, or
  /// a short human-readable error message otherwise.
  Future<String?> testConnection() async {
    final result = await chat(
      messages: const [
        {'role': 'user', 'content': 'ping'},
      ],
      temperature: 0,
      maxTokens: 10,
    );

    return result.error == null
        ? null
        : aiErrorMessage(t.nitido_ai, result.error);
  }
}

final _random = Random();

/// An id for a tool call that came without it. Each result has to say the id of
/// its call.
String newToolCallId() =>
    'call_${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(1 << 20)}';

/// The arguments of a tool call, or its result, as a JSON object. The ones that
/// are not readable were already answered with an error, so they are empty.
Map<String, dynamic> decodeToolArguments(Object? json) {
  try {
    final decoded = jsonDecode(json as String);
    return decoded is Map<String, dynamic> ? decoded : {'result': decoded};
  } on FormatException {
    return {};
  }
}
