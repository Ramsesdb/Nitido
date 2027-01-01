import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/home/dashboard.page.dart';
import 'package:nitido/app/home/dashboard_widgets/defaults.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/look_sheet.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_layout.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_look.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry_bootstrap.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/app/home/dashboard_widgets/widgets/currency_balances_widget.dart';
import 'package:nitido/app/home/widgets/account_equivalent.dart';
import 'package:nitido/app/home/widgets/dashboard_sticky_header.dart';
import 'package:nitido/app/layout/page_context.dart';
import 'package:nitido/app/settings/widgets/background_settings.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';

import '../../support/app_database.dart';
import '../../support/hidden_mode.dart';
import '../../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();
  setUpAll(registerDashboardWidgets);

  final service = DashboardLayoutService.instance;

  Future<void> save(DashboardLayout layout) async {
    service.save(layout);
    await service.flush();
  }

  Future<void> showDashboard(
    WidgetTester tester, [
    DashboardLayout Function(DashboardLayout layout)? look,
  ]) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);

    final layout = DashboardLayoutDefaults.fallback();
    await tester.runAsync(() => save(look?.call(layout) ?? layout));
    await tester.pumpWidget(
      wrapWithApp(const PageContext(isInTabs: true, child: DashboardPage())),
    );
    await settle(tester);
  }

  DashboardLayout sticky(DashboardLayout layout) =>
      layout.copyWith(look: const DashboardLook(stickyHeader: true));

  double stickyOpacity(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(DashboardStickyHeader),
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  Future<void> scrollDown(WidgetTester tester) async {
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -400),
    );
    await settle(tester);
  }

  testWidgets('the header that follows is off until it is chosen', (
    tester,
  ) async {
    await showDashboard(tester);
    final usual = find.byType(DashboardStickyHeader).evaluate().length;
    await unmount(tester);

    expect(usual, 0);
  });

  testWidgets('the header follows when scrolling, without the eye', (
    tester,
  ) async {
    await tester.runAsync(() => addAccount('usd', iniValue: 100));
    await showDashboard(tester, sticky);
    final atTop = stickyOpacity(tester);
    await scrollDown(tester);
    final below = stickyOpacity(tester);
    final text = textOf(tester, find.byType(DashboardStickyHeader));
    final eyes = find
        .descendant(
          of: find.byType(DashboardStickyHeader),
          matching: find.byType(IconButton),
        )
        .evaluate()
        .length;
    await unmount(tester);

    expect(atTop, 0);
    expect(below, 1);
    expect(text, contains(r'$100'));
    expect(eyes, 0);
  });

  testWidgets('Hidden Mode keeps the savings out of the new totals', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('normal', iniValue: 100);
      await addAccount('saving', iniValue: 900, type: AccountType.saving);
      await enableHiddenMode();
    });
    addTearDown(HiddenModeService.instance.unlockWithBiometric);
    await showDashboard(
      tester,
      (layout) => sticky(layout).copyWith(
        widgets: [
          WidgetDescriptor.create(
            type: WidgetType.currencyBalances,
            size: WidgetSize.fullWidth,
          ),
          ...layout.widgets,
        ],
      ),
    );
    final header = textOf(tester, find.byType(DashboardStickyHeader));
    final balances = textOf(tester, find.byType(CurrencyBalancesWidget));
    await unmount(tester);

    expect(header, contains(r'$100'));
    expect(header, isNot(contains('1,000')));
    expect(balances, contains(r'$100'));
    expect(balances, isNot(contains('1,000')));
  });

  testWidgets('the private mode hides the amounts of the new widgets', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('usd', iniValue: 100);
      await addAccount('ves', currency: 'VES', iniValue: 5000);
      await addRate(100);
      await PrivateModeService.instance.setPrivateMode(true);
    });
    addTearDown(() => PrivateModeService.instance.setPrivateMode(false));
    await showDashboard(
      tester,
      (layout) => sticky(
        layout.withPreset(LookPreset.rial),
      ).withDetail(DetailLevel.detailed),
    );
    final displayers = [
      for (final type in [
        DashboardStickyHeader,
        CurrencyBalancesWidget,
        AccountEquivalent,
      ])
        tester
            .widgetList<CurrencyDisplayer>(
              find.descendant(
                of: find.byType(type),
                matching: find.byType(CurrencyDisplayer),
              ),
            )
            .toList(),
    ];
    await unmount(tester);

    for (final ofType in displayers) {
      expect(ofType, isNotEmpty);
      expect(ofType.every((d) => d.followPrivateMode), isTrue);
    }
  });

  testWidgets('a single button changes the rate, and another the currency', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('ves', currency: 'VES', iniValue: 10000);
      await addRate(100);
      await addRate(200, source: 'paralelo');
    });
    await showDashboard(
      tester,
      (layout) => sticky(layout.withPreset(LookPreset.rial)),
    );
    final header = find.byType(DashboardStickyHeader);
    final bcv = textOf(tester, header);

    await tester.tap(find.text('BCV').first);
    await settle(tester);
    final paralelo = textOf(tester, header);

    await tester.tap(find.text('VES').first);
    await settle(tester);
    final bolivars = textOf(tester, header);
    await unmount(tester);

    expect(bcv, contains(r'$100'));
    expect(paralelo, contains(r'$50'));
    expect(bolivars, contains('10,000'));
  });

  testWidgets('every look fits in a narrow screen with big text', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await addAccount('Cuenta de nómina en bolívares', currency: 'VES');
      await addAccount('Ahorros para las vacaciones', iniValue: 1234567.89);
      await addRate(486.4);
      await addRate(561.2, source: 'paralelo');
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(340, 2600);
    addTearDown(tester.view.reset);

    final usual = DashboardLayoutDefaults.fallback();
    for (final layout in [
      for (final preset in LookPreset.values)
        sticky(usual.withPreset(preset)).withDetail(DetailLevel.detailed),
      sticky(usual).withDetail(DetailLevel.clean),
      usual.copyWith(
        widgets: [
          for (final widget in usual.widgets)
            widget.copyWith(
              config: {
                ...widget.config,
                'buttonSize': 'large',
                'shape': 'card',
                'align': 'center',
              },
            ),
        ],
      ),
    ]) {
      await tester.runAsync(() => save(layout));
      await tester.pumpWidget(
        wrapWithApp(
          const PageContext(isInTabs: true, child: DashboardPage()),
          textScale: 1.3,
        ),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    }
  });

  testWidgets('the sheet changes the look and says the level of detail', (
    tester,
  ) async {
    await tester.runAsync(() => save(DashboardLayoutDefaults.fallback()));
    await tester.pumpWidget(wrapWithApp(LookSheet(onEditBlocks: () {})));
    await settle(tester, 2);

    await tester.tap(find.text('Limpio'));
    await settle(tester, 2);
    expect(service.current.detail, DetailLevel.clean);

    await tester.tap(find.text('El saldo te sigue al bajar'));
    await settle(tester, 2);
    expect(service.current.look.stickyHeader, isTrue);

    await tester.tap(find.text('Como siempre'));
    await settle(tester, 2);
    expect(service.current.detail, DetailLevel.normal);
    expect(service.current.look.stickyHeader, isFalse);
    await unmount(tester);
  });

  testWidgets('pure black keeps the color that was chosen before', (
    tester,
  ) async {
    await tester.runAsync(
      () => UserSettingService.instance.setItem(SettingKey.amoledMode, '1'),
    );
    await tester.pumpWidget(
      wrapWithApp(const SingleChildScrollView(child: BackgroundSettings())),
    );

    await tester.tap(find.text('Neutro').first);
    await settle(tester, 3);
    expect(appStateSettings[SettingKey.amoledMode], '0');
    expect(appStateSettings[SettingKey.darkBackground], '121212');

    await tester.tap(find.text('Negro'));
    await settle(tester, 3);
    expect(appStateSettings[SettingKey.amoledMode], '1');
    expect(appStateSettings[SettingKey.darkBackground], '121212');
    expect(appStateSettings[SettingKey.lightBackground], isNull);
    await unmount(tester);
  });
}
