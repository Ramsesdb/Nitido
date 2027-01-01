import 'package:flutter/material.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/dashboard_options.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// How the accounts are shown, saved in `WidgetDescriptor.config['mode']`.
enum AccountsViewMode {
  list,
  carousel;

  static AccountsViewMode fromConfig(Object? raw) =>
      raw == carousel.name ? carousel : list;
}

/// How to show the accounts of the dashboard, and what of each one.
class AccountsConfigSheet extends StatelessWidget {
  const AccountsConfigSheet({super.key, required this.descriptor});

  final WidgetDescriptor descriptor;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context).home.dashboard_widgets;

    return DashboardOptionsSheet(
      descriptor: descriptor,
      name: t.account_carousel.name,
      options: [
        ChoiceOption('mode', t.options.view, [
          (AccountsViewMode.list.name, t.account_carousel.list),
          (AccountsViewMode.carousel.name, t.account_carousel.carousel),
        ]),
        SwitchOption('showCurrency', t.options.account_currency),
        SwitchOption('showChange', t.options.account_change),
        SwitchOption('showEquivalent', t.options.equivalent, absent: false),
      ],
    );
  }
}
