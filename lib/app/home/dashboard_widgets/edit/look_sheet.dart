import 'package:flutter/material.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/dashboard_options.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_look.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/app/settings/pages/appareance_settings.page.dart';
import 'package:nitido/core/presentation/button_size.dart';
import 'package:nitido/core/presentation/widgets/choice_pills.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The look of the whole dashboard. Every change is seen at once behind it.
///
/// [onEditBlocks] is for what is of each widget.
Future<void> showLookSheet(
  BuildContext context, {
  required VoidCallback onEditBlocks,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  // To see what changes
  barrierColor: Colors.transparent,
  builder: (_) => LookSheet(onEditBlocks: onEditBlocks),
);

class LookSheet extends StatelessWidget {
  const LookSheet({super.key, required this.onEditBlocks});

  final VoidCallback onEditBlocks;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context).home.dashboard_widgets.look;
    final service = DashboardLayoutService.instance;
    final textTheme = Theme.of(context).textTheme;

    Widget title(String text, [String? description]) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: textTheme.titleSmall),
          if (description != null)
            Text(description, style: textTheme.bodySmall),
        ],
      ),
    );

    return StreamBuilder(
      stream: service.stream,
      initialData: service.current,
      builder: (context, snapshot) {
        final layout = snapshot.data!;
        final look = layout.look;

        return DashboardSheet(
          title: t.title,
          children: [
            title(t.start_from, t.start_from_descr),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final (preset, label) in [
                    (LookPreset.original, t.original),
                    (LookPreset.monekin, t.monekin),
                    (LookPreset.rial, t.rial),
                  ])
                    ActionChip(
                      label: Text(label),
                      onPressed: () => service.save(layout.withPreset(preset)),
                    ),
                ],
              ),
            ),
            title(t.detail, t.detail_descr),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ChoicePills<DetailLevel>(
                  framed: true,
                  options: [
                    ChoicePill(DetailLevel.clean, t.clean),
                    ChoicePill(DetailLevel.normal, t.normal),
                    ChoicePill(DetailLevel.detailed, t.detailed),
                  ],
                  selected: layout.detail,
                  onSelected: (level) => service.save(layout.withDetail(level)),
                ),
              ),
            ),
            title(t.page),
            SwitchListTile(
              title: Text(t.sticky_header),
              subtitle: Text(t.sticky_header_descr),
              value: look.stickyHeader,
              onChanged: (value) =>
                  service.updateLook(look.copyWith(stickyHeader: value)),
            ),
            SwitchListTile(
              title: Text(t.gradient),
              subtitle: Text(t.gradient_descr),
              value: look.topGradient,
              onChanged: (value) =>
                  service.updateLook(look.copyWith(topGradient: value)),
            ),
            title(t.add_button),
            ChoiceTile<bool>(
              label: t.shape,
              options: [
                ChoicePill(false, t.round),
                ChoicePill(true, t.squared),
              ],
              selected: look.addButtonSquared,
              onSelected: (value) =>
                  service.updateLook(look.copyWith(addButtonSquared: value)),
            ),
            ChoiceTile<ButtonSize>(
              label: t.size,
              options: [
                ChoicePill(ButtonSize.small, t.small),
                ChoicePill(ButtonSize.normal, t.medium),
                ChoicePill(ButtonSize.large, t.large),
              ],
              selected: look.addButtonSize,
              onSelected: (value) =>
                  service.updateLook(look.copyWith(addButtonSize: value)),
            ),
            SwitchListTile(
              title: Text(t.solid),
              subtitle: Text(t.solid_descr),
              value: look.addButtonSolid,
              onChanged: (value) =>
                  service.updateLook(look.copyWith(addButtonSolid: value)),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: Text(t.colors),
              subtitle: Text(t.colors_descr),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).pop();
                RouteUtils.pushRoute(const AppareanceSettingsPage());
              },
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_customize_outlined),
              title: Text(t.blocks),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).pop();
                onEditBlocks();
              },
            ),
          ],
        );
      },
    );
  }
}
