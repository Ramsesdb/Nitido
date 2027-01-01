import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/button_size.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/core/presentation/widgets/choice_pills.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Something that can be chosen of a widget, saved in its config.
sealed class DashboardOption {
  const DashboardOption(this.key, this.label);

  final String key;
  final String label;
}

class SwitchOption extends DashboardOption {
  const SwitchOption(super.key, super.label, {this.absent = true});

  /// The value when the widget does not have it saved.
  final bool absent;
}

class ChoiceOption extends DashboardOption {
  const ChoiceOption(super.key, super.label, this.choices, {this.absent});

  /// The value and the name of each one.
  final List<(String, String)> choices;

  /// The value when the widget does not have it saved. The first one if null.
  final String? absent;
}

ChoiceOption buttonSizeOption(BuildContext context) {
  final t = Translations.of(context).home.dashboard_widgets;

  return ChoiceOption('buttonSize', t.options.button_size, [
    (ButtonSize.small.name, t.look.small),
    (ButtonSize.normal.name, t.look.medium),
    (ButtonSize.large.name, t.look.large),
  ], absent: ButtonSize.normal.name);
}

/// A name with its [ChoicePills] below.
class ChoiceTile<T> extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<ChoicePill<T>> options;
  final T? selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ChoicePills<T>(
          framed: true,
          options: options,
          selected: selected,
          onSelected: onSelected,
        ),
      ],
    ),
  );
}

/// The [options] of a widget of the dashboard, which changes at once.
class DashboardOptionsList extends StatelessWidget {
  const DashboardOptionsList({
    super.key,
    required this.descriptor,
    required this.options,
  });

  final WidgetDescriptor descriptor;
  final List<DashboardOption> options;

  @override
  Widget build(BuildContext context) {
    final service = DashboardLayoutService.instance;

    return StreamBuilder(
      stream: service.stream,
      initialData: service.current,
      builder: (context, snapshot) {
        final config =
            (snapshot.data?.findByInstanceId(descriptor.instanceId) ??
                    descriptor)
                .config;

        void change(String key, Object value) =>
            service.mergeConfig(descriptor.instanceId, {key: value});

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final option in options)
              switch (option) {
                SwitchOption(:final key, :final absent) => SwitchListTile(
                  title: Text(option.label),
                  value: switch (config[key]) {
                    final bool value => value,
                    _ => absent,
                  },
                  onChanged: (value) => change(key, value),
                ),
                ChoiceOption(:final key, :final choices, :final absent) =>
                  ChoiceTile<String>(
                    label: option.label,
                    options: [
                      for (final (value, label) in choices)
                        ChoicePill(value, label),
                    ],
                    selected: choices.any((choice) => choice.$1 == config[key])
                        ? config[key] as String
                        : absent ?? choices.first.$1,
                    onSelected: (value) => change(key, value),
                  ),
              },
          ],
        );
      },
    );
  }
}

/// A sheet with a title and a button to close it. Low enough to see above it
/// what is being changed.
class DashboardSheet extends StatelessWidget {
  const DashboardSheet({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(Translations.of(context).ui_actions.done),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 16),
                children: children,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sheet of a widget that only has [options].
class DashboardOptionsSheet extends StatelessWidget {
  const DashboardOptionsSheet({
    super.key,
    required this.descriptor,
    required this.name,
    required this.options,
    this.children = const [],
  });

  final WidgetDescriptor descriptor;
  final String name;
  final List<DashboardOption> options;

  /// Below the [options].
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DashboardSheet(
    title: Translations.of(
      context,
    ).home.dashboard_widgets.options.configure.replaceAll('{name}', name),
    children: [
      DashboardOptionsList(descriptor: descriptor, options: options),
      ...children,
    ],
  );
}
