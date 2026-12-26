import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/services/ai/ai_credentials.dart';
import 'package:nitido/core/services/ai/ai_credentials_store.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/firebase_credentials_cipher.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';
import 'package:nitido/core/utils/logger.dart';

/// The API keys and the PIN that the previous versions uploaded, encrypted in a
/// way that anyone could undo. They are not uploaded anymore.
///
/// Saves the ones of the [document] that this device does not have. Returns
/// whether the PIN of the hidden mode was one of them.
Future<bool> restoreLegacyCredentials(Json document, String uid) async {
  Future<String?> read(String field) async {
    final encrypted = document[field];
    if (encrypted is! String || encrypted.isEmpty) return null;

    try {
      final value = await FirebaseCredentialsCipher.instance.decryptForUser(
        encrypted,
        uid,
      );
      return value.isEmpty ? null : value;
    } catch (e) {
      Logger.printDebug('Sync: can not decrypt $field: $e');
      return null;
    }
  }

  final ai = AiCredentialsStore.instance;

  for (final provider in AiProviderType.values) {
    if (await ai.loadCredentials(provider) != null) continue;

    final field = 'ai_${provider.storageId}';
    // The first versions only had this provider
    final isNexus = provider == AiProviderType.nexus;

    final apiKey =
        await read('${field}_apiKey') ??
        (isNexus ? await read('nexusApiKey') : null);
    if (apiKey == null) continue;

    await ai.saveCredentials(
      AiCredentials(
        providerType: provider,
        apiKey: apiKey,
        model:
            await read('${field}_model') ??
            (isNexus ? await read('nexusModel') : null),
        baseUrl: await read('${field}_baseUrl'),
      ),
    );
  }

  if (!await BinanceCredentialsStore.instance.hasCredentials()) {
    final apiKey = await read('binanceApiKey');
    final apiSecret = await read('binanceSecret');

    if (apiKey != null && apiSecret != null) {
      await BinanceCredentialsStore.instance.save(
        apiKey: apiKey,
        apiSecret: apiSecret,
      );
    }
  }

  if (await HiddenModeService.instance.hasPin()) return false;

  final hash = await read('hiddenModePinHash');
  final salt = await read('hiddenModePinSalt');
  if (hash == null || salt == null) return false;

  await HiddenModeService.instance.writePinHashAndSalt(hash, salt);
  return true;
}
