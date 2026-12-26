import 'package:flutter/material.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// How the accounts are shown, saved in `WidgetDescriptor.config['mode']`.
enum AccountsViewMode {
  list,
  carousel;

  static AccountsViewMode fromConfig(Object? raw) =>
      raw == carousel.name ? carousel : list;
}

/// How to show the accounts of the dashboard: as a list or as a carousel.
class AccountsConfigSheet extends StatelessWidget {
  const AccountsConfigSheet({super.key, required this.descriptor});

  final WidgetDescriptor descriptor;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context).home.dashboard_widgets.account_carousel;
    final current = AccountsViewMode.fromConfig(descriptor.config['mode']);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(t.name, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final (mode, icon, label) in [
            (AccountsViewMode.list, Icons.view_list_rounded, t.list),
            (
              AccountsViewMode.carousel,
              Icons.view_carousel_rounded,
              t.carousel,
            ),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              selected: mode == current,
              trailing: mode == current
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () {
                DashboardLayoutService.instance.updateConfig(
                  descriptor.instanceId,
                  <String, dynamic>{...descriptor.config, 'mode': mode.name},
                );
                Navigator.of(context).pop();
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
