import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/settings/widgets/settings_list_utils.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/padding.extension.dart';
import 'package:nitido/core/services/auto_import/background/local_notification_service.dart';
import 'package:nitido/core/services/auto_import/capture/permission_coordinator.dart';
import 'package:nitido/core/services/notifications/reminders_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:permission_handler/permission_handler.dart';

/// The reminders of the payments and of the movements to review. Both are off
/// until the user turns them on.
class RemindersSettingsPage extends StatefulWidget {
  const RemindersSettingsPage({super.key});

  @override
  State<RemindersSettingsPage> createState() => _RemindersSettingsPageState();
}

class _RemindersSettingsPageState extends State<RemindersSettingsPage> {
  late final AppLifecycleListener _lifecycle;

  /// Whether Android shows the notifications of the app.
  bool _areAllowed = true;

  @override
  void initState() {
    super.initState();
    // The user may change it in the settings of the system
    _lifecycle = AppLifecycleListener(onResume: _checkPermission);
    _checkPermission();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _checkPermission() async {
    final areAllowed = await LocalNotificationService.instance.plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.areNotificationsEnabled();
    if (mounted) setState(() => _areAllowed = areAllowed ?? true);
  }

  Future<void> _setReminder(SettingKey key, bool value) async {
    // Only asked for when a reminder is turned on
    if (value &&
        !await PermissionCoordinator.instance.requestPostNotifications()) {
      await _checkPermission();
      return;
    }

    await UserSettingService.instance.setItem(key, value ? '1' : '0');
    await _apply();
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: RemindersService.time,
    );
    if (time == null) return;

    await RemindersService.setTime(time);
    await _apply();
  }

  Future<void> _apply() async {
    if (mounted) setState(() {});
    await RemindersService.instance.sync();
    await _checkPermission();
  }

  Widget _reminderSwitch(
    SettingKey key, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) => SwitchListTile.adaptive(
    secondary: Icon(icon),
    title: Text(title),
    subtitle: Text(subtitle),
    value: appStateSettings[key] == '1',
    onChanged: (value) => _setReminder(key, value),
  );

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).settings.reminders;
    final theme = Theme.of(context);

    return PageFramework(
      title: texts.title,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 16).withSafeBottom(context),
        child: ListTileTheme(
          data: getSettingListTileStyle(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!_areAllowed)
                ListTile(
                  leading: Icon(
                    Icons.notifications_off_outlined,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(texts.blocked),
                  subtitle: Text(texts.blocked_descr),
                  onTap: openAppSettings,
                ),
              _reminderSwitch(
                SettingKey.pendingReminders,
                icon: Icons.event_repeat_rounded,
                title: texts.payments,
                subtitle: texts.payments_descr,
              ),
              _reminderSwitch(
                SettingKey.reviewReminder,
                icon: Icons.inbox_outlined,
                title: texts.review,
                subtitle: texts.review_descr,
              ),
              ListTile(
                leading: const Icon(Icons.access_time_rounded),
                title: Text(texts.time),
                trailing: Text(RemindersService.time.format(context)),
                onTap: _pickTime,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(texts.privacy, style: theme.textTheme.bodySmall),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
