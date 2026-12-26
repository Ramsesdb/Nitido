import 'package:http/http.dart' as http;
import 'package:nitido/core/services/ai/ai_service.dart';
import 'package:nitido/core/services/ai/providers/nexus_provider.dart';

typedef LoadSecret = Future<String?> Function();

typedef _CompleteMultimodal =
    Future<String?> Function({
      required String systemPrompt,
      required String userPrompt,
      required String imageBase64,
      double temperature,
      int maxTokens,
    });

/// The entry of the receipts and the bank statements to the active provider,
/// whichever it is. In spite of its name, it is not only for Nexus.
@Deprecated('Use AiService.instance instead')
class NexusAiService {
  NexusAiService._(this._completeMultimodal);

  static final instance = NexusAiService._(
    AiService.instance.completeMultimodal,
  );

  factory NexusAiService.forTesting({
    required http.Client client,
    required LoadSecret loadApiKey,
    LoadSecret? loadModel,
    Duration requestTimeout = const Duration(seconds: 15),
  }) => NexusAiService._(
    ({
      required systemPrompt,
      required userPrompt,
      required imageBase64,
      temperature = 0.1,
      maxTokens = 2048,
    }) async =>
        NexusProvider(
          apiKey: await loadApiKey() ?? '',
          model: await loadModel?.call() ?? kNexusToolsModel,
          client: client,
          requestTimeout: requestTimeout,
        ).completeMultimodal(
          systemPrompt: systemPrompt,
          userPrompt: userPrompt,
          imageBase64: imageBase64,
          temperature: temperature,
          maxTokens: maxTokens,
        ),
  );

  final _CompleteMultimodal _completeMultimodal;

  /// See [AiService.completeMultimodal].
  Future<String?> completeMultimodal({
    required String systemPrompt,
    required String userPrompt,
    required String imageBase64,
    double temperature = 0.1,
    int maxTokens = 2048,
  }) => _completeMultimodal(
    systemPrompt: systemPrompt,
    userPrompt: userPrompt,
    imageBase64: imageBase64,
    temperature: temperature,
    maxTokens: maxTokens,
  );
}
