import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/settings/pages/auto_import/capture_permissions.page.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Tells whether the notifications of the banks are really arriving, and helps
/// to solve it if they are not.
class ListenerStatusCard extends StatelessWidget {
  const ListenerStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).settings.auto_import.listener;

    return ValueListenableBuilder(
      valueListenable: AutoImportController.instance.state,
      builder: (context, state, _) {
        final lastEventAt = state.lastEventAt;
        final (color, icon, title, description) = switch (state.listener) {
          ListenerState.off => (null, null, '', ''),
          ListenerState.connected => (
            Colors.green,
            Icons.check_circle_outline,
            texts.connected,
            lastEventAt == null
                ? texts.no_events
                : texts.last_event(
                    date: DateFormat.MMMd(
                      LocaleSettings.currentLocale.languageCode,
                    ).add_Hm().format(lastEventAt),
                  ),
          ),
          ListenerState.disconnected => (
            Colors.amber,
            Icons.link_off,
            texts.disconnected,
            texts.disconnected_descr,
          ),
          ListenerState.noPermission => (
            Colors.red,
            Icons.lock_outline,
            texts.no_permission,
            texts.no_permission_descr,
          ),
        };
        if (color == null) return const SizedBox.shrink();

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 0,
          color: color.shade50,
          child: ListTile(
            leading: Icon(icon, color: color.shade900),
            title: Text(title),
            titleTextStyle: TextStyle(
              color: color.shade900,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            subtitle: Text(description),
            subtitleTextStyle: TextStyle(color: color.shade900, fontSize: 12.5),
            onTap: () => state.listener == ListenerState.noPermission
                ? RouteUtils.pushRoute(const CapturePermissionsPage())
                : AutoImportController.instance.refresh(),
          ),
        );
      },
    );
  }
}
