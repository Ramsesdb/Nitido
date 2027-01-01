import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_layout.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_look.dart';
import 'package:nitido/app/home/dashboard_widgets/models/migrator.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/core/presentation/button_size.dart';

void main() {
  WidgetDescriptor widget(
    WidgetType type, [
    Map<String, dynamic> config = const {},
  ]) => WidgetDescriptor.create(
    type: type,
    size: WidgetSize.fullWidth,
    config: config,
  );

  DashboardLayout layout() => DashboardLayout(
    schemaVersion: DashboardLayout.currentSchemaVersion,
    widgets: [
      ...DashboardLayoutMigrator.topWidgets(),
      widget(WidgetType.quickUse, {
        'chips': ['goToCalculator'],
      }),
      widget(WidgetType.accountCarousel, {
        'accountIds': ['a', 'b'],
      }),
      widget(WidgetType.exchangeRateCard, {
        'currencies': ['EUR'],
      }),
      widget(WidgetType.recentTransactions, {'limit': 3}),
    ],
  );

  List<String> ids(DashboardLayout layout) => [
    for (final widget in layout.widgets) widget.instanceId,
  ];

  test('no look removes or moves a widget, nor what it shows', () {
    final before = layout();
    final looks = [
      for (final preset in LookPreset.values) before.withPreset(preset),
      for (final level in DetailLevel.values) before.withDetail(level),
    ];

    for (final after in looks) {
      expect(ids(after).take(before.widgets.length), ids(before));
      expect(after.widgets[3].config['chips'], ['goToCalculator']);
      expect(after.widgets[4].config['accountIds'], ['a', 'b']);
      expect(after.widgets[5].config['currencies'], ['EUR']);
      expect(after.widgets[6].config, {'limit': 3});
    }
  });

  test('the level of detail is recognized', () {
    expect(layout().detail, DetailLevel.normal);

    for (final level in DetailLevel.values) {
      expect(layout().withDetail(level).detail, level);
    }

    final changed = layout().withDetail(DetailLevel.clean);
    final widgets = [...changed.widgets];
    widgets[0] = widgets[0].copyWith(
      config: {...widgets[0].config, 'showEquivalent': true},
    );
    expect(changed.copyWith(widgets: widgets).detail, isNull);
  });

  test('the original look undoes the others', () {
    final rial = layout()
        .withPreset(LookPreset.rial)
        .withDetail(DetailLevel.clean);
    final original = rial.withPreset(LookPreset.original);
    final balance = original.widgets.first.config;

    expect(original.look.toJson(), const DashboardLook().toJson());
    expect(original.detail, DetailLevel.normal);
    expect(balance['align'], 'start');
    expect(balance['showChart'], isTrue);
    expect(balance['currencies'], isEmpty);
    expect(original.widgets[1].config['buttonSize'], 'normal');
    expect(original.widgets[3].config['showLabels'], isTrue);
  });

  test('the look is saved with the layout', () {
    final saved = layout().copyWith(
      look: const DashboardLook(
        stickyHeader: true,
        topGradient: true,
        addButtonSquared: true,
        addButtonSolid: true,
        addButtonSize: ButtonSize.large,
      ),
    );
    final json = jsonDecode(jsonEncode(saved.toJson())) as Map<String, dynamic>;
    final read = DashboardLayoutMigrator.migrate(json);

    expect(read.didMutate, isFalse);
    expect(read.layout.look.toJson(), saved.look.toJson());
  });
}
