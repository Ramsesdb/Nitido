import 'package:http/http.dart' as http;
import 'package:nitido/core/services/ai/ai_completion_result.dart';
import 'package:nitido/core/services/ai/ai_credentials.dart';
import 'package:nitido/core/services/ai/ai_credentials_store.dart';
import 'package:nitido/core/services/ai/ai_error_message.dart';
import 'package:nitido/core/services/ai/ai_provider.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';
import 'package:nitido/core/services/ai/providers/anthropic_provider.dart';
import 'package:nitido/core/services/ai/providers/gemini_provider.dart';
import 'package:nitido/core/services/ai/providers/nexus_provider.dart';
import 'package:nitido/core/services/ai/providers/openai_provider.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The model of Nexus for the images and the tools when the user did not choose
/// one. Its automatic model may not support them.
const kNexusToolsModel = 'openai/gpt-4.1-mini';

/// Singleton dispatcher in front of every BYOK provider.
///
/// Looks up the active credentials from [AiCredentialsStore], builds the
/// matching [AiProvider] implementation, and forwards the request. Every
/// feature goes through here, so the data of the user is only sent to the
/// provider they chose, and each key only to its own server.
class AiService {
  AiService._()
    : _credentialsStore = AiCredentialsStore.instance,
      _client = null;

  static final AiService instance = AiService._();

  /// Test-only constructor — accepts a custom credentials store and client.
  AiService.forTesting({
    AiCredentialsStore? credentialsStore,
    http.Client? client,
  }) : _credentialsStore = credentialsStore ?? AiCredentialsStore.instance,
       _client = client;

  final AiCredentialsStore _credentialsStore;
  final http.Client? _client;

  /// Provider-agnostic chat completion.
  ///
  /// Returns the assistant text, or `null` if no provider is configured /
  /// the request fails.
  Future<String?> complete({
    required List<Map<String, String>> messages,
    double? temperature,
    int? maxTokens,
  }) async {
    final creds = await _credentialsStore.loadActiveCredentials();
    if (creds == null) return null;
    final provider = buildProvider(creds);
    return provider.complete(
      messages: messages,
      temperature: temperature,
      maxTokens: maxTokens,
      model: resolveEffectiveModel(creds),
    );
  }

  /// A turn of a conversation with tools. See [AiProvider.chat].
  ///
  /// The caller owns the loop: this only returns the calls of the model, so
  /// that the ones that save something can wait for the user.
  Future<AiCompletionResult> chat({
    required List<Map<String, dynamic>> messages,
    List<Map<String, dynamic>> tools = const [],
    Object toolChoice = 'auto',
    String? model,
    double? temperature,
    int? maxTokens,
    void Function(String chunk)? onTextChunk,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    final creds = await _credentialsStore.loadActiveCredentials();
    if (creds == null) {
      return const AiCompletionResult(
        finishReason: AiCompletionFinishReason.unavailable,
        error: 'missing_api_key',
      );
    }

    return buildProvider(creds).chat(
      messages: messages,
      tools: tools,
      toolChoice: toolChoice,
      model: model ?? _toolsModelOf(creds),
      temperature: temperature,
      maxTokens: maxTokens,
      onTextChunk: onTextChunk,
      timeout: timeout,
    );
  }

  /// Asks the active provider about an image. See
  /// [AiProvider.completeMultimodal].
  Future<String?> completeMultimodal({
    required String systemPrompt,
    required String userPrompt,
    required String imageBase64,
    double temperature = 0.1,
    int maxTokens = 2048,
  }) async {
    final creds = await _credentialsStore.loadActiveCredentials();
    if (creds == null) return null;

    return buildProvider(creds).completeMultimodal(
      systemPrompt: systemPrompt,
      userPrompt: userPrompt,
      imageBase64: imageBase64,
      temperature: temperature,
      maxTokens: maxTokens,
      model: _toolsModelOf(creds),
      timeout: const Duration(seconds: 30),
    );
  }

  String _toolsModelOf(AiCredentials creds) =>
      creds.providerType == AiProviderType.nexus &&
          (creds.model ?? '').trim().isEmpty
      ? kNexusToolsModel
      : resolveEffectiveModel(creds);

  /// Returns `true` when an active provider is configured AND has a non
  /// empty API key. Cheap shortcut for callers that want to short-circuit
  /// before building prompts.
  Future<bool> isConfigured() async {
    final creds = await _credentialsStore.loadActiveCredentials();
    return creds != null && creds.apiKey.trim().isNotEmpty;
  }

  /// Tests reachability of the active provider. Returns `null` on success
  /// and a short error message on failure (no provider, network, HTTP status,
  /// etc.).
  Future<String?> testActiveProviderConnection() async {
    final creds = await _credentialsStore.loadActiveCredentials();
    if (creds == null) return aiErrorMessage(t.nitido_ai, 'missing_api_key');
    return buildProvider(creds).testConnection();
  }

  /// Tests reachability of the supplied [creds] without persisting them as
  /// the active provider. Used by the setup wizard to validate the key the
  /// user is currently typing before committing it to secure storage.
  ///
  /// Returns `null` on success and a short error message otherwise.
  Future<String?> testCredentials(AiCredentials creds) =>
      buildProvider(creds).testConnection();

  /// Picks the right concrete provider for [creds].
  AiProvider buildProvider(AiCredentials creds) {
    final effectiveModel = resolveEffectiveModel(creds);
    switch (creds.providerType) {
      case AiProviderType.nexus:
        return NexusProvider(
          apiKey: creds.apiKey,
          baseUrl: creds.baseUrl,
          model: effectiveModel,
          client: _client,
        );
      case AiProviderType.openai:
        return OpenAiProvider(
          apiKey: creds.apiKey,
          model: effectiveModel,
          client: _client,
        );
      case AiProviderType.anthropic:
        return AnthropicProvider(
          apiKey: creds.apiKey,
          model: effectiveModel,
          client: _client,
        );
      case AiProviderType.gemini:
        return GeminiProvider(
          apiKey: creds.apiKey,
          model: effectiveModel,
          client: _client,
        );
    }
  }

  /// Resolves which model id to send to the provider.
  ///
  /// Rules:
  ///   - If `creds.model` is null/empty → return `defaultModel` for the type.
  ///   - For free-text providers (Nexus) → return the stored value verbatim.
  ///   - Otherwise, only return the stored value if it is in the catalog;
  ///     fall back to the default when the user picked something stale.
  String resolveEffectiveModel(AiCredentials creds) {
    final stored = creds.model;
    if (stored == null || stored.isEmpty) {
      return creds.providerType.defaultModel;
    }
    if (creds.providerType.allowsFreeTextModel) return stored;
    return creds.providerType.models.contains(stored)
        ? stored
        : creds.providerType.defaultModel;
  }
}
