import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_layout.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';

/// Task 3.7 — Layout vacío + introSeen='1' applies fallback().
///
/// Spec: `dashboard-layout` § Fallback (Scenario "returning user sin
/// layout en Firebase").
DashboardWidgetSpec _stubSpec(WidgetType type) {
  return DashboardWidgetSpec(
    type: type,
    displayName: (_) => type.name,
    icon: Icons.widgets_outlined,
    defaultSize: type == WidgetType.exchangeRateCard
        ? WidgetSize.medium
        : WidgetSize.fullWidth,
    allowedSizes: const <WidgetSize>{WidgetSize.medium, WidgetSize.fullWidth},
    builder: (_, _, {required editing}) => const SizedBox.shrink(),
  );
}

void main() {
  setUpAll(() {
    final registry = DashboardWidgetRegistry.instance;
    registry.reset();
    for (final type in WidgetType.values) {
      registry.register(_stubSpec(type));
    }
  });

  tearDownAll(() {
    DashboardWidgetRegistry.instance.reset();
  });

  late List<String> writes;
  late DashboardLayoutService service;

  setUp(() {
    writes = [];
    service = DashboardLayoutService.forTesting(
      debounceMs: 1,
      writer: (encoded) async => writes.add(encoded),
    );
  });

  tearDown(() async {
    appStateData.remove(AppDataKey.introSeen);
    appStateSettings.remove(SettingKey.dashboardLayout);
    await service.dispose();
  });

  Future<void> load({required String introSeen, required String layout}) {
    appStateData[AppDataKey.introSeen] = introSeen;
    appStateSettings[SettingKey.dashboardLayout] = layout;

    return service.loadOrFallback();
  }

  String encode(List<WidgetDescriptor> widgets, {int? schemaVersion}) =>
      jsonEncode(
        DashboardLayout(
          schemaVersion: schemaVersion ?? DashboardLayout.currentSchemaVersion,
          widgets: widgets,
        ).toJson(),
      );

  const chosen = WidgetDescriptor(
    instanceId: 'user-pick',
    type: WidgetType.quickUse,
    size: WidgetSize.fullWidth,
  );

  test('an empty layout gets the default one after the onboarding', () async {
    await load(introSeen: '1', layout: '[]');

    expect(service.current.widgets, hasLength(7));
    expect(service.current.widgets.first.type, WidgetType.totalBalanceSummary);
    expect(writes, [jsonEncode(service.current.toJson())]);
  });

  test('an empty layout stays empty during the onboarding', () async {
    await load(introSeen: '0', layout: '[]');

    expect(service.current.isEmpty, isTrue);
    expect(writes, isEmpty);
  });

  test('the layout of the user is not replaced', () async {
    await load(introSeen: '1', layout: encode([chosen]));

    expect(service.current.widgets.single.instanceId, 'user-pick');
    expect(writes, isEmpty);
  });

  test('the layout of a newer version is not overwritten', () async {
    await load(
      introSeen: '1',
      layout: encode([
        chosen,
      ], schemaVersion: DashboardLayout.currentSchemaVersion + 1),
    );

    expect(service.isFutureVersion, isTrue);
    // The page is not left without figures
    expect(service.current.widgets, hasLength(7));
    expect(writes, isEmpty);

    // Until another one is stored
    await load(introSeen: '1', layout: '[]');
    expect(service.isFutureVersion, isFalse);
    expect(writes, hasLength(1));
  });

  test('loading discards the edits of the previous layout', () async {
    service.add(chosen);
    await load(introSeen: '0', layout: '[]');
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(service.current.isEmpty, isTrue);
    expect(writes, isEmpty);
  });
}
