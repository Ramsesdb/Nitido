import 'package:nitido/core/services/ai/ai_provider.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';
import 'package:nitido/core/services/ai/providers/openai_provider.dart';

/// BYOK provider that talks to the Nexus AI gateway (OpenAI-compatible), or to
/// the server of the user when there is a [baseUrl].
///
/// Nexus accepts free-text model identifiers and routes them to the right
/// upstream provider, so the dispatcher passes whatever the user typed in
/// settings without validating it against [AiProviderType.nexus.models].
class NexusProvider extends OpenAiProvider {
  NexusProvider({
    required super.apiKey,
    String? baseUrl,
    super.model = '',
    super.client,
    super.requestTimeout = const Duration(seconds: 15),
  }) : baseUrl = (baseUrl == null || baseUrl.trim().isEmpty)
           ? 'https://api.ramsesdb.tech'
           : baseUrl.trim().replaceAll(RegExp(r'/+$'), '');

  final String baseUrl;

  /// The address of a server of the user as it has to be saved, or null if
  /// nothing would be sent to it.
  static String? addressOf(String typed) {
    final address = typed.contains('://') ? typed : 'https://$typed';
    final uri = Uri.tryParse(address);

    return uri != null && uri.host.isNotEmpty && isSafeAiAddress(uri)
        ? address
        : null;
  }

  @override
  AiProviderType get type => AiProviderType.nexus;

  @override
  Uri uriOf(AiChatRequest request) => Uri.parse('$baseUrl/v1/chat/completions');

  @override
  Map<String, dynamic> bodyOf(AiChatRequest request) =>
      super.bodyOf(request)..removeWhere((_, value) => value == '');
}
