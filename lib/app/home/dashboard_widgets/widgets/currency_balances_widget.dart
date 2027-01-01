import 'package:flutter/material.dart';
import 'package:nitido/app/home/dashboard_widgets/dashboard_scope.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/dashboard_options.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry.dart';
import 'package:nitido/app/home/widgets/converted_amount.dart';
import 'package:nitido/app/home/widgets/visible_balance.dart';
import 'package:nitido/core/models/currency/currency_display_policy_resolver.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// The money that there is in each currency, without converting it.
class CurrencyBalancesWidget extends StatefulWidget {
  const CurrencyBalancesWidget({
    super.key,
    required this.rateSource,
    this.showEquivalent = true,
    this.refreshTick = 0,
  });

  final String rateSource;

  /// Below each one, in the main currency of the user.
  final bool showEquivalent;

  final int refreshTick;

  @override
  State<CurrencyBalancesWidget> createState() => _CurrencyBalancesWidgetState();
}

class _CurrencyBalancesWidgetState extends State<CurrencyBalancesWidget> {
  late var _data = _getData();

  Stream<(VisibleBalance, String)> _getData() => Rx.combineLatest2(
    watchVisibleBalance(),
    CurrencyDisplayPolicyResolver.instance.watch(),
    (balance, policy) => (balance, policy.displayCurrencies().first),
  );

  @override
  void didUpdateWidget(CurrencyBalancesWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTick != widget.refreshTick) _data = _getData();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context).home.dashboard_widgets.currency_balances;

    return CardWithHeader(
      title: t.name,
      bodyPadding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      body: StreamBuilder(
        stream: _data,
        builder: (context, snapshot) => switch (snapshot.data) {
          null => const Skeletonizer(child: Bone(width: 160, height: 36)),
          (final data, final primary) => _buildRows(context, data, primary),
        },
      ),
    );
  }

  Widget _buildRows(BuildContext context, VisibleBalance data, String primary) {
    final colors = Theme.of(context).colorScheme;
    final balances = [
      for (final MapEntry(:key, :value) in data.balance.entries)
        if (value.abs() >= 0.005) (key, value),
    ]..sort((a, b) => a.$1.compareTo(b.$1));

    if (balances.isEmpty) {
      return Text(
        Translations.of(context).home.dashboard_widgets.currency_balances.empty,
        style: TextStyle(color: colors.onSurfaceVariant),
      );
    }

    return Column(
      children: [
        for (final (code, amount) in balances)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(
                    code,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ConvertedAmountText(
                        amount: (total: amount, missingCurrencies: const {}),
                        currencyCode: code,
                        integerStyle: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colors.onSurface,
                        ),
                      ),
                      if (widget.showEquivalent && code != primary)
                        ConvertedAmountText(
                          amount: data.rates.convertAll(
                            {code: amount},
                            to: primary,
                            source: widget.rateSource,
                          ),
                          currencyCode: primary,
                          prefix: '≈ ',
                          integerStyle: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

void registerCurrencyBalancesWidget() {
  DashboardWidgetRegistry.instance.register(
    DashboardWidgetSpec(
      type: WidgetType.currencyBalances,
      displayName: (ctx) =>
          Translations.of(ctx).home.dashboard_widgets.currency_balances.name,
      description: (ctx) => Translations.of(
        ctx,
      ).home.dashboard_widgets.currency_balances.description,
      icon: Icons.toll_rounded,
      defaultSize: WidgetSize.fullWidth,
      allowedSizes: const {WidgetSize.medium, WidgetSize.fullWidth},
      builder: (context, descriptor, {required editing}) {
        final scope = DashboardScope.of(context);

        return CurrencyBalancesWidget(
          key: ValueKey('${descriptor.type.name}-${descriptor.instanceId}'),
          rateSource: scope.rateSource,
          refreshTick: scope.refreshTick,
          showEquivalent: descriptor.config['showEquivalent'] != false,
        );
      },
      configEditor: (context, descriptor) {
        final t = Translations.of(context).home.dashboard_widgets;

        return DashboardOptionsSheet(
          descriptor: descriptor,
          name: t.currency_balances.name,
          options: [SwitchOption('showEquivalent', t.options.equivalent)],
        );
      },
    ),
  );
}
