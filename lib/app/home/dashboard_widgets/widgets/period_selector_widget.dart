import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/button_size.dart';
import 'package:nitido/app/home/dashboard_widgets/dashboard_scope.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/dashboard_options.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry.dart';
import 'package:nitido/app/home/widgets/dashboard_period_selector.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

void registerPeriodSelectorWidget() {
  DashboardWidgetRegistry.instance.register(
    DashboardWidgetSpec(
      type: WidgetType.periodSelector,
      displayName: (ctx) =>
          Translations.of(ctx).home.dashboard_widgets.period_selector.name,
      description: (ctx) => Translations.of(
        ctx,
      ).home.dashboard_widgets.period_selector.description,
      icon: Icons.calendar_month_rounded,
      defaultSize: WidgetSize.fullWidth,
      allowedSizes: const {WidgetSize.fullWidth},
      builder: (context, descriptor, {required editing}) {
        final scope = DashboardScope.of(context);

        return DashboardPeriodSelector(
          period: scope.dateRangeService.datePeriod,
          isLocked: HiddenModeService.instance.isLocked,
          onChanged: scope.onPeriodChanged,
          asMenu: descriptor.config['style'] == 'menu',
          size: ButtonSize.fromConfig(descriptor.config['buttonSize']),
        );
      },
      configEditor: (context, descriptor) {
        final t = Translations.of(context).home.dashboard_widgets;

        return DashboardOptionsSheet(
          descriptor: descriptor,
          name: t.period_selector.name,
          options: [
            ChoiceOption('style', t.look.shape, [
              ('pills', t.options.buttons),
              ('menu', t.options.menu),
            ]),
            buttonSizeOption(context),
          ],
        );
      },
    ),
  );
}
