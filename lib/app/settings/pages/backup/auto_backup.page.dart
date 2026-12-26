import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/settings/widgets/pin_modal.dart';
import 'package:nitido/app/settings/widgets/settings_list_utils.dart';
import 'package:nitido/core/database/backup/auto_backup_logic.dart';
import 'package:nitido/core/database/backup/auto_backup_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/styles/big_button_style.dart';
import 'package:nitido/core/presentation/widgets/inline_info_card.dart';
import 'package:nitido/core/presentation/widgets/persistent_footer_button.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:permission_handler/permission_handler.dart';

/// What to tell the user about an automatic copy that failed or lacks something
String autoBackupErrorText(AutoBackupError error) => switch (error) {
  AutoBackupError.folderUnavailable => t.backup.auto.errors.folder_unavailable,
  AutoBackupError.incomplete => t.backup.auto.errors.incomplete,
  AutoBackupError.failed => t.backup.auto.errors.failed,
  AutoBackupError.missingFiles => t.backup.auto.errors.missing_files,
};

/// The settings of the copies that the app saves on its own in a folder
class AutoBackupPage extends StatefulWidget {
  const AutoBackupPage({super.key});

  @override
  State<AutoBackupPage> createState() => _AutoBackupPageState();
}

class _AutoBackupPageState extends State<AutoBackupPage> {
  final _service = AutoBackupService.instance;

  late Future<String?> _folderName = _service.folderName();
  bool _isCopying = false;

  /// The copies have the accounts of the hidden mode, so it asks for the PIN
  Future<bool> _canSeeEverything() async =>
      !HiddenModeService.instance.isLocked || await showUnlockPinModal(context);

  Future<void> _set(SettingKey key, String value) async {
    await UserSettingService.instance.setItem(key, value);
    if (mounted) setState(() {});
  }

  /// Returns false if the user does not pick a folder
  Future<bool> _pickFolder() async {
    try {
      if (!await _service.pickFolder()) {
        NitidoSnackbar.info(SnackbarParams(t.backup.no_directory_selected));
        return false;
      }
    } catch (e) {
      NitidoSnackbar.error(SnackbarParams.fromError(e));
      return false;
    }

    if (mounted) {
      // In a block, as `setState` can not receive the future
      setState(() {
        _folderName = _service.folderName();
      });
    }
    return true;
  }

  Future<void> _copyNow() async {
    setState(() => _isCopying = true);

    try {
      await _service.backupNow();
      // Saved, but it can lack something
      if (_service.lastError case final warning?) {
        NitidoSnackbar.warning(SnackbarParams(autoBackupErrorText(warning)));
      } else {
        NitidoSnackbar.success(SnackbarParams(t.backup.auto.done));
      }
    } catch (_) {
      NitidoSnackbar.error(
        SnackbarParams(
          autoBackupErrorText(_service.lastError ?? AutoBackupError.failed),
        ),
      );
    } finally {
      if (mounted) setState(() => _isCopying = false);
    }
  }

  Future<void> _turn(bool on) async {
    if (!on) return _set(SettingKey.autoBackupEnabled, '0');

    if (!await _canSeeEverything()) return;
    if (_service.folder == null && !await _pickFolder()) return;

    await _set(SettingKey.autoBackupEnabled, '1');
    await _askToNotify();
    // Now, so the user knows soon if the folder does not work
    if (mounted) await _copyNow();
  }

  Future<void> _changeFolder() async {
    if (!await _canSeeEverything() || !await _pickFolder()) return;
    if (mounted && _service.isEnabled) await _copyNow();
  }

  /// To be able to tell the user that a copy failed
  Future<void> _askToNotify() async {
    if (!Platform.isAndroid) return;

    try {
      await Permission.notification.request();
    } catch (e) {
      debugPrint('Can not ask for the notifications: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context).backup.auto;
    final isEnabled = _service.isEnabled;
    final lastBackup = _service.lastBackupDate;
    final lastError = _service.lastError;

    return PageFramework(
      title: t.title,
      persistentFooterButtons: isEnabled
          ? [
              PersistentFooterButton(
                child: FilledButton.icon(
                  style: getBigButtonStyle(context),
                  icon: _isCopying
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.backup_rounded),
                  label: Text(t.back_up_now),
                  onPressed: _isCopying
                      ? null
                      : () async {
                          if (await _canSeeEverything()) await _copyNow();
                        },
                ),
              ),
            ]
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16),
        child: ListTileTheme(
          data: getSettingListTileStyle(context),
          child: Column(
            children: [
              SwitchListTile(
                title: Text(t.title),
                subtitle: Text(t.descr),
                value: isEnabled,
                onChanged: _isCopying ? null : _turn,
              ),
              InlineInfoCard(
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                mode: InlineInfoCardMode.warn,
                text: t.warning,
              ),
              if (isEnabled) ...[
                if (lastError != null)
                  InlineInfoCard(
                    margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    mode: InlineInfoCardMode.custom(
                      bgColor: Theme.of(context).colorScheme.errorContainer,
                      iconColor: Theme.of(context).colorScheme.onErrorContainer,
                      icon: Icons.error_outline_rounded,
                    ),
                    text: autoBackupErrorText(lastError),
                  ),
                ListTile(
                  title: Text(t.folder),
                  subtitle: FutureBuilder(
                    future: _folderName,
                    builder: (context, snapshot) =>
                        Text(snapshot.data ?? t.no_folder),
                  ),
                  trailing: const Icon(Icons.folder_open_rounded),
                  onTap: _isCopying ? null : _changeFolder,
                ),
                _ChoiceTile(
                  title: t.frequency,
                  selected: _service.frequency,
                  choices: {
                    AutoBackupFrequency.weekly: t.weekly,
                    AutoBackupFrequency.monthly: t.monthly,
                  },
                  onChanged: (frequency) =>
                      _set(SettingKey.autoBackupFrequency, frequency.name),
                ),
                _ChoiceTile(
                  title: t.keep,
                  description: t.keep_descr,
                  selected: _service.keep,
                  choices: {
                    for (final keep in AutoBackupLogic.keepOptions)
                      keep: '$keep',
                  },
                  onChanged: (keep) => _set(SettingKey.autoBackupKeep, '$keep'),
                ),
                ListTile(
                  title: Text(t.last),
                  subtitle: Text(
                    lastBackup == null
                        ? t.never
                        : DateFormat.yMMMd().add_Hm().format(lastBackup),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A setting with few choices, all visible
class _ChoiceTile<T> extends StatelessWidget {
  const _ChoiceTile({
    required this.title,
    this.description,
    required this.selected,
    required this.choices,
    required this.onChanged,
  });

  final String title;
  final String? description;
  final T selected;
  final Map<T, String> choices;
  final void Function(T) onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (description != null) Text(description!),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<T>(
              showSelectedIcon: false,
              segments: [
                for (final MapEntry(:key, :value) in choices.entries)
                  ButtonSegment(value: key, label: Text(value)),
              ],
              selected: {selected},
              onSelectionChanged: (choice) => onChanged(choice.single),
            ),
          ),
        ],
      ),
    );
  }
}
