import 'package:flutter/material.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/settings/widgets/settings_list_utils.dart';
import 'package:nitido/core/database/services/user-setting/app_lock_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/padding.extension.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class AppLockSettingsPage extends StatefulWidget {
  const AppLockSettingsPage({super.key});

  @override
  State<AppLockSettingsPage> createState() => _AppLockSettingsPageState();
}

class _AppLockSettingsPageState extends State<AppLockSettingsPage> {
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _biometricEnabled = appStateSettings[SettingKey.biometricEnabled] == '1';
  }

  /// Both changes ask for authentication: to be sure that the user will be able
  /// to unlock the app, and that nobody else removes the lock.
  Future<void> _onChanged(bool value) async {
    final t = Translations.of(context);
    final result = await AppLockService.instance.authenticate(
      t.settings.security.biometric.reason,
    );

    switch (result) {
      case DeviceAuthResult.failed:
        return;
      case DeviceAuthResult.noCredentials when value:
        NitidoSnackbar.warning(
          SnackbarParams(t.settings.security.biometric.no_credentials),
        );
        return;
      case DeviceAuthResult.success || DeviceAuthResult.noCredentials:
        await AppLockService.instance.setEnabled(value);
        if (mounted) setState(() => _biometricEnabled = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return PageFramework(
      title: t.settings.security.biometric.section_title,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16).withSafeBottom(context),
        child: ListTileTheme(
          data: getSettingListTileStyle(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              createListSeparator(
                context,
                t.settings.security.biometric.section_title,
              ),
              SwitchListTile.adaptive(
                secondary: const Icon(Icons.fingerprint_outlined),
                title: Text(t.settings.security.biometric.title),
                subtitle: Text(t.settings.security.biometric.descr),
                value: _biometricEnabled,
                onChanged: _onChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
