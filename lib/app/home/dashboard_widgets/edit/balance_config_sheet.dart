import 'package:flutter/material.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/dashboard_options.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// What is shown with the balance, and how.
class BalanceConfigSheet extends StatelessWidget {
  const BalanceConfigSheet({super.key, required this.descriptor});

  final WidgetDescriptor descriptor;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context).home.dashboard_widgets;

    return DashboardOptionsSheet(
      descriptor: descriptor,
      name: t.total_balance_summary.name,
      options: [
        // The balances without it are of the first versions, with a card
        ChoiceOption('style', t.options.frame, [
          ('card', t.options.card),
          ('header', t.options.no_card),
        ]),
        ChoiceOption('align', t.options.align, [
          ('start', t.options.start),
          ('center', t.options.center),
        ]),
        ChoiceOption('rateButton', t.options.rate_button, [
          ('both', t.options.both),
          ('single', t.options.single),
          ('none', t.options.none),
        ]),
        buttonSizeOption(context),
        SwitchOption('showChart', t.options.chart, absent: false),
        SwitchOption('showEquivalent', t.options.equivalent),
        SwitchOption('showDeltaPill', t.options.change),
        SwitchOption('showRate', t.options.rate, absent: false),
        SwitchOption('showEye', t.options.eye),
      ],
      children: [_CurrencyButtons(descriptor: descriptor)],
    );
  }
}

class _CurrencyButtons extends StatefulWidget {
  const _CurrencyButtons({required this.descriptor});

  final WidgetDescriptor descriptor;

  @override
  State<_CurrencyButtons> createState() => _CurrencyButtonsState();
}

class _CurrencyButtonsState extends State<_CurrencyButtons> {
  /// The currencies that the total can be converted to
  final _available = ExchangeRateService.instance.getExchangeRates().map(
    (rates) => {'USD', for (final rate in rates) rate.currencyCode},
  );

  List<String> get _chosen {
    final config =
        (DashboardLayoutService.instance.current.findByInstanceId(
                  widget.descriptor.instanceId,
                ) ??
                widget.descriptor)
            .config;
    final chosen = config['currencies'];
    return chosen is List ? chosen.whereType<String>().toList() : [];
  }

  void _toggle(String code, bool isShown) {
    final chosen = [
      for (final other in _chosen)
        if (other != code) other,
      if (isShown) code,
    ];

    setState(() {
      DashboardLayoutService.instance.mergeConfig(
        widget.descriptor.instanceId,
        {
          'currencies': chosen,
          // Without buttons there would be no way to go back to the main one
          if (chosen.length < 2) 'displayCurrency': null,
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context).home.dashboard_widgets.options;
    final textTheme = Theme.of(context).textTheme;
    final chosen = _chosen;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.currency_buttons, style: textTheme.bodyLarge),
          Text(t.currency_buttons_descr, style: textTheme.bodySmall),
          const SizedBox(height: 8),
          StreamBuilder(
            stream: _available,
            builder: (context, snapshot) => Wrap(
              spacing: 8,
              children: [
                for (final code in {...chosen, ...?snapshot.data})
                  FilterChip(
                    label: Text(code),
                    selected: chosen.contains(code),
                    onSelected: (isShown) => _toggle(code, isShown),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
