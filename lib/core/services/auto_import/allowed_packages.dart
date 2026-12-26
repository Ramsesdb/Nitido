import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';

import 'profiles/bank_profiles_registry.dart';
import 'supported_banks.dart';

/// Whether the texts of the banks may be sent to the AI. Both switches are off
/// until the user turns them on.
bool get isAiParserEnabled =>
    appStateSettings[SettingKey.nexusAiEnabled] == '1' &&
    appStateSettings[SettingKey.genericLlmParserEnabled] == '1';

/// The packages whose notifications the AI has to read: those of the banks
/// without a parser of their own that the user turned on, while the AI is on.
Set<String> aiParsedPackages() {
  if (!isAiParserEnabled) return const {};

  final enabledBanks = UserSettingService.instance.aiParsedBanks;

  return {
    for (final bank in kSupportedBanks)
      if (!bank.hasDedicatedParser && enabledBanks.contains(bank.profileId))
        ...bank.packageNames,
  };
}

bool get _isAutoImportOn =>
    appStateSettings[SettingKey.autoImportEnabled] == '1';

/// The only apps whose notifications can be read, with the current settings.
///
/// When it is empty, nothing has to be listened to.
Set<String> allowedNotificationPackages() =>
    _isAutoImportOn && appStateSettings[SettingKey.notifListenerEnabled] == '1'
    ? {..._sendersOf(CaptureChannel.notification), ...aiParsedPackages()}
    : const {};

/// The numbers of the banks whose SMS can be read, from the notifications of the
/// app of messages.
Set<String> allowedSmsSenders() =>
    _isAutoImportOn && appStateSettings[SettingKey.smsImportEnabled] == '1'
    ? _sendersOf(CaptureChannel.sms)
    : const {};

Set<String> _sendersOf(CaptureChannel channel) => {
  for (final profile in bankProfilesRegistry)
    if (profile.channel == channel &&
        UserSettingService.instance.isProfileEnabled(profile.profileId))
      ...profile.knownSenders,
};
