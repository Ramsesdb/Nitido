import 'package:nitido/i18n/generated/translations.g.dart';

/// What to tell the user about an error of `AiCompletionResult.error` or
/// `AgentRunResult.error`. The codes that are not about the connection or the
/// provider, such as a wrong answer of the model, have a generic message.
String aiErrorMessage(Translations$nitido_ai$en t, String? code) =>
    switch (code) {
      'missing_api_key' => t.ai_error_missing_key,
      'http_401' || 'http_403' => t.ai_error_wrong_key,
      'http_402' || 'http_429' => t.ai_error_quota,
      'timeout' => t.ai_error_timeout,
      'network_error' => t.ai_error_network,
      'gateway_unavailable' => t.voice_flow_gateway_unavailable,
      'insecure_address' => t.ai_error_insecure_address,
      _ when code != null && code.startsWith('http_') => t.ai_error_http(
        status: code.substring('http_'.length),
      ),
      _ => t.chat_error_generic,
    };
