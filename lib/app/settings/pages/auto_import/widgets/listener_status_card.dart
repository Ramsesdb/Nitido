import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/settings/pages/auto_import/capture_permissions.page.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/auto_import/auto_import_controller.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Tells whether the notifications of the banks are really arriving, and helps
/// to solve it if they are not.
class ListenerStatusCard extends StatelessWidget {
  const ListenerStatusCard({super.key, this.margin = EdgeInsets.zero});

  /// Only used when there is something to show.
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).settings.auto_import.listener;
    final colors = Theme.of(context).colorScheme;
    final appColors = AppColors.of(context);
    final warning = isAppInDarkBrightness(context)
        ? Colors.amber.shade300
        : Colors.amber.shade900;

    return ValueListenableBuilder(
      valueListenable: AutoImportController.instance.state,
      builder: (context, state, _) {
        final lastEventAt = state.lastEventAt;
        final (color, icon, title, description) = switch (state.listener) {
          ListenerState.off => (null, null, '', ''),
          ListenerState.connected => (
            appColors.successText,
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
            warning,
            Icons.link_off,
            texts.disconnected,
            texts.disconnected_descr,
          ),
          ListenerState.noPermission => (
            appColors.dangerText,
            Icons.lock_outline,
            texts.no_permission,
            texts.no_permission_descr,
          ),
        };
        if (color == null) return const SizedBox.shrink();

        final decoration = cardSurfaceDecoration(context);

        return Padding(
          padding: margin,
          child: DecoratedBox(
            decoration: decoration,
            child: Material(
              type: MaterialType.transparency,
              borderRadius: decoration.borderRadius,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                horizontalTitleGap: 12,
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                title: Text(title),
                titleTextStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                subtitle: Text(description),
                subtitleTextStyle: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant, fontSize: 13),
                onTap: () => state.listener == ListenerState.noPermission
                    ? RouteUtils.pushRoute(const CapturePermissionsPage())
                    : AutoImportController.instance.refresh(),
              ),
            ),
          ),
        );
      },
    );
  }
}
