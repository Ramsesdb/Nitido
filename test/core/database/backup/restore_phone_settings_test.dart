import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/auto_import/allowed_packages.dart';
import 'package:path_provider/path_provider.dart';

import '../../../support/app_database.dart';
import '../../../support/file_picker.dart';

/// Restoring a backup must not open what this phone protects, nor start to send
/// data that it did not send.
void main() {
  useAppDatabase();

  Future<void> set(Map<SettingKey, String?> settings) async {
    for (final MapEntry(:key, :value) in settings.entries) {
      await UserSettingService.instance.setItem(key, value);
    }
  }

  /// Restores a backup made with the settings [backup], in a phone that has the
  /// ones of [phone] by then.
  Future<void> restore({
    required Map<SettingKey, String?> backup,
    required Map<SettingKey, String?> phone,
  }) async {
    await set(backup);
    final folder = (await getApplicationDocumentsDirectory()).path;
    final file = File('$folder/backup.db');
    if (await file.exists()) await file.delete();
    await db.customStatement('VACUUM INTO ?', [file.path]);
    await set(phone);

    selectFile(file.path);
    expect(await BackupDatabaseService().importDatabase(), isTrue);
  }

  String? setting(SettingKey key) => appStateSettings[key];

  test('what this phone protects stays protected', () async {
    await restore(
      backup: {
        SettingKey.biometricEnabled: '0',
        SettingKey.hiddenModeEnabled: '0',
        SettingKey.firebaseSyncEnabled: '1',
      },
      phone: {
        SettingKey.biometricEnabled: '1',
        SettingKey.hiddenModeEnabled: '1',
        SettingKey.firebaseSyncEnabled: '0',
      },
    );

    expect(setting(SettingKey.biometricEnabled), '1');
    expect(setting(SettingKey.hiddenModeEnabled), '1');
    expect(setting(SettingKey.firebaseSyncEnabled), '0');
  });

  test('a backup can protect more than this phone did', () async {
    await restore(
      backup: {
        SettingKey.biometricEnabled: '1',
        SettingKey.firebaseSyncEnabled: '0',
      },
      phone: {
        SettingKey.biometricEnabled: '0',
        SettingKey.firebaseSyncEnabled: '1',
      },
    );

    expect(setting(SettingKey.biometricEnabled), '1');
    expect(setting(SettingKey.firebaseSyncEnabled), '0');
  });

  test('undoing brings back the synchronization that the restore turned '
      'off', () async {
    await restore(
      backup: {SettingKey.firebaseSyncEnabled: '0'},
      phone: {SettingKey.firebaseSyncEnabled: '1'},
    );
    expect(setting(SettingKey.firebaseSyncEnabled), '0');

    await BackupDatabaseService().undoLastRestore();

    expect(setting(SettingKey.firebaseSyncEnabled), '1');
  });

  test('undoing does not turn on a synchronization that was off', () async {
    await restore(
      backup: {SettingKey.firebaseSyncEnabled: '1'},
      phone: {SettingKey.firebaseSyncEnabled: '0'},
    );

    await BackupDatabaseService().undoLastRestore();

    expect(setting(SettingKey.firebaseSyncEnabled), '0');
  });

  test('what is sent to the AI is what this phone sent', () async {
    const sent = [
      SettingKey.nexusAiEnabled,
      SettingKey.genericLlmParserEnabled,
      SettingKey.aiCategorizationEnabled,
      SettingKey.aiChatEnabled,
      SettingKey.aiInsightsEnabled,
      SettingKey.aiBudgetPredictionEnabled,
      SettingKey.receiptAiEnabled,
      SettingKey.aiVoiceEnabled,
    ];
    await restore(
      backup: {
        for (final key in sent) key: '1',
        SettingKey.aiParsedBanks: 'banesco_notif',
        SettingKey.activeAiProvider: 'openai',
      },
      phone: {
        for (final key in sent) key: '0',
        SettingKey.aiParsedBanks: '',
        SettingKey.activeAiProvider: 'nexus',
      },
    );

    for (final key in sent) {
      expect(setting(key), '0', reason: key.name);
    }
    expect(isAiParserEnabled, isFalse);
    expect(aiParsedPackages(), isEmpty);
    expect(setting(SettingKey.activeAiProvider), 'nexus');
  });

  test('a new phone does not turn on the photos and voice for the AI that the '
      'backup had off', () async {
    await restore(
      backup: {
        SettingKey.receiptAiEnabled: '0',
        SettingKey.aiVoiceEnabled: '0',
      },
      // As installed: both on
      phone: {
        SettingKey.receiptAiEnabled: '1',
        SettingKey.aiVoiceEnabled: null,
      },
    );

    expect(setting(SettingKey.receiptAiEnabled), '0');
    expect(setting(SettingKey.aiVoiceEnabled), '0');
  });

  test('a phone without any AI setting does not take the ones of the backup, '
      'and keeps its own data', () async {
    await addAccount('in the backup');
    await restore(
      backup: {
        SettingKey.nexusAiEnabled: '1',
        SettingKey.genericLlmParserEnabled: '1',
        SettingKey.accentColor: 'ff0000',
      },
      phone: {
        SettingKey.nexusAiEnabled: null,
        SettingKey.genericLlmParserEnabled: null,
        SettingKey.accentColor: 'auto',
      },
    );

    expect(isAiParserEnabled, isFalse);
    // The rest is the one of the backup
    expect(setting(SettingKey.accentColor), 'ff0000');
    expect((await db.select(db.accounts).get()).single.id, 'in the backup');
  });
}
