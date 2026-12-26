import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/currencies/exchange_rate_form.dart';
import 'package:nitido/app/currencies/refresh_exchange_rates.dart';
import 'package:nitido/app/currencies/widgets/rate_source_badge.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/string.extension.dart';
import 'package:nitido/core/models/currency/currency_display_policy.dart';
import 'package:nitido/core/models/currency/currency_display_policy_resolver.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Builder mutable usado por el spec del `exchangeRateCard` para abrir su
/// configEditor sin obligar al archivo del widget a importar el sheet
/// (que vive en `edit/exchange_rate_config_sheet.dart`). El bootstrap conecta
/// el builder real tras registrar el spec — ver
/// `registry_bootstrap.dart::registerDashboardWidgets`.
///
/// Mientras esté en `null`, el spec devuelve un placeholder informativo
/// para que el patrón sea seguro de invocar incluso si el wiring no se
/// completó (raro — solo afectaría tests que olviden bootstrap).
///
/// Misma indirección que [quickUseConfigEditorBuilder] — ver ADR-5 en
/// `openspec/changes/exchange-rate-widget-config/design.md`.
Widget Function(BuildContext, WidgetDescriptor)?
exchangeRateConfigEditorBuilder;

/// Compares the exchange rates of the markets of Venezuela: one row for each
/// currency, and one column for each market. Tap a currency to type its rate by
/// hand.
class ExchangeRateCardWidget extends StatefulWidget {
  const ExchangeRateCardWidget({
    super.key,
    this.currencies = const <String>['USD', 'EUR'],
    this.sources = const <String>['bcv', 'paralelo'],
    this.pivotCurrency,
  });

  /// Currencies to display, besides the ones that the user has chosen for the
  /// dashboard.
  final List<String> currencies;

  /// Markets to display. See [RateSource.dbValue].
  final List<String> sources;

  /// Currency in which the values are given. By default, the bolivar if it is
  /// one of the displayed currencies, or the preferred currency of the user.
  final String? pivotCurrency;

  @override
  State<ExchangeRateCardWidget> createState() => _ExchangeRateCardWidgetState();
}

class _ExchangeRateCardWidgetState extends State<ExchangeRateCardWidget> {
  final Stream<CurrencyDisplayPolicy> _policy = CurrencyDisplayPolicyResolver
      .instance
      .watch();
  final Stream<ExchangeRateTable> _rates = ExchangeRateService.instance
      .watchRates();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final t = Translations.of(context);

    final cardContent = Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.currency_exchange, size: 18, color: primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t.currencies.exchange_rates,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              IconButton(
                tooltip: t.currencies.exchange_rate_refresh.title,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                onPressed: () => refreshExchangeRates(context),
              ),
            ],
          ),
          const SizedBox(height: 4),
          StreamBuilder<CurrencyDisplayPolicy>(
            stream: _policy,
            builder: (context, policySnapshot) => StreamBuilder(
              stream: _rates,
              builder: (context, ratesSnapshot) {
                final policy = policySnapshot.data;
                final rates = ratesSnapshot.data;

                if (policy == null || rates == null) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }

                return _buildTable(context, policy, rates);
              },
            ),
          ),
        ],
      ),
    );

    if (isDark) {
      return Padding(
        padding: const EdgeInsets.all(4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: primary.withValues(alpha: 0.1),
              width: 0.5,
            ),
          ),
          child: cardContent,
        ),
      );
    } else {
      return Card(child: cardContent);
    }
  }

  Widget _buildTable(
    BuildContext context,
    CurrencyDisplayPolicy policy,
    ExchangeRateTable rates,
  ) {
    final theme = Theme.of(context);

    final codes = {
      for (final code in [...widget.currencies, ...policy.displayCurrencies()])
        code.toUpperCase(),
    };

    final pivot =
        widget.pivotCurrency?.trim().nullIfEmpty()?.toUpperCase() ??
        (codes.contains('VES') ? 'VES' : policy.displayCurrencies().first);

    // The dollar is what everybody looks at in Venezuela
    final rowCodes = {if (pivot == 'VES') 'USD', ...codes}..remove(pivot);

    final markets = [
      for (final source in [RateSource.bcv, RateSource.paralelo])
        if (widget.sources.contains(source.dbValue)) source,
    ];

    final rows = {
      for (final code in rowCodes)
        code: [
          for (final market in markets)
            // Without bolivars all the markets are the same one
            if (code == 'VES' || pivot == 'VES' || market == markets.first)
              rates.marketRate(market, from: code, to: pivot)
            else
              null,
        ],
    }..removeWhere((_, values) => values.nonNulls.isEmpty);

    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          Translations.of(context).currencies.empty,
          style: theme.textTheme.bodySmall,
        ),
      );
    }

    final showsAverage =
        markets.length > 1 &&
        rows.values.any((values) => values.nonNulls.length > 1);

    Widget buildValue(double? value, {Color? color}) => Text(
      _format(value),
      style: theme.textTheme.bodyMedium!.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
        fontWeight: FontWeight.w600,
        color: value == null
            ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
            : color,
      ),
    );

    TableRow buildRow(List<Widget> cells, {required EdgeInsets padding}) =>
        TableRow(
          children: [
            for (final (index, cell) in cells.indexed)
              Padding(
                padding: padding,
                child: Align(
                  alignment: index == 0
                      ? AlignmentDirectional.centerStart
                      : AlignmentDirectional.centerEnd,
                  child: cell,
                ),
              ),
          ],
        );

    final table = Table(
      columnWidths: const {0: FlexColumnWidth()},
      defaultColumnWidth: const FixedColumnWidth(72),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        buildRow([
          const SizedBox.shrink(),
          for (final market in markets)
            RateSourceBadge(rawSource: market.dbValue),
          if (showsAverage) const _AverageBadge(),
        ], padding: const EdgeInsets.only(bottom: 6)),
        for (final MapEntry(key: code, value: values) in rows.entries)
          buildRow([
            InkWell(
              onTap: () => _typeRate(context, code, pivot: pivot),
              child: Text(
                '${_symbols[code] ?? ''}$code',
                style: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final value in values) buildValue(value),
            if (showsAverage)
              buildValue(
                values.nonNulls.length > 1 ? values.nonNulls.average : null,
                color: theme.colorScheme.tertiary,
              ),
          ], padding: const EdgeInsets.symmetric(vertical: 5)),
      ],
    );

    // A rate can be from many days ago, and it looks the same as a new one
    final dates = [
      for (final market in markets)
        if (rates
                .ratesOf('USD', target: 'VES')
                .firstWhereOrNull(
                  (rate) => RateSource.fromDb(rate.source) == market,
                )
            case final rate? when pivot == 'VES' || rows.containsKey('VES'))
          '${market.displayName}: ${DateFormat.yMMMd().format(rate.date.toLocal())}',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        table,
        if (dates.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              dates.join(' · '),
              style: theme.textTheme.labelSmall!.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
      ],
    );
  }

  static const _symbols = {
    'USD': '\$ ',
    'EUR': '€ ',
    'VES': 'Bs. ',
    'GBP': '£ ',
    'BRL': 'R\$ ',
  };

  String _format(double? value) {
    if (value == null) return '—';
    if (value >= 1000) return value.toStringAsFixed(0);
    if (value >= 0.01) return value.toStringAsFixed(2);
    return value.toStringAsFixed(4);
  }

  Future<void> _typeRate(
    BuildContext context,
    String code, {
    required String pivot,
  }) async {
    final preferredCurrency =
        appStateSettings[SettingKey.preferredCurrency] ?? 'USD';

    final currency = await CurrencyService.instance
        .getCurrencyByCode(code == preferredCurrency ? pivot : code)
        .first;

    if (!context.mounted) return;

    await addExchangeRate(context, currency: currency);
  }
}

class _AverageBadge extends StatelessWidget {
  const _AverageBadge();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: cs.tertiary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.tertiary.withValues(alpha: 0.4)),
      ),
      child: Text(
        'Prom.',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: cs.tertiary,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

/// Registra el spec del widget `exchangeRateCard`.
void registerExchangeRateCardWidget() {
  DashboardWidgetRegistry.instance.register(
    DashboardWidgetSpec(
      type: WidgetType.exchangeRateCard,
      displayName: (ctx) =>
          Translations.of(ctx).home.dashboard_widgets.exchange_rate_card.name,
      description: (ctx) => Translations.of(
        ctx,
      ).home.dashboard_widgets.exchange_rate_card.description,
      icon: Icons.currency_exchange,
      defaultSize: WidgetSize.medium,
      allowedSizes: const <WidgetSize>{WidgetSize.medium, WidgetSize.fullWidth},
      defaultConfig: const <String, dynamic>{
        'currencies': <String>['VES', 'EUR'],
        'sources': <String>['bcv', 'paralelo'],
        // null ⇒ auto-derivar el pivot (VES si está en el set efectivo,
        // si no preferredCurrency). Un código no-nulo (e.g. "USD") fuerza
        // el pivot manualmente.
        'pivotCurrency': null,
      },
      recommendedFor: const <String>{'save_usd', 'analyze'},
      builder: (context, descriptor, {required editing}) {
        final rawCurrencies = descriptor.config['currencies'];
        final currencies = rawCurrencies is List
            ? rawCurrencies.whereType<String>().toList(growable: false)
            : const <String>['VES', 'EUR'];
        final rawSources = descriptor.config['sources'];
        final sources = rawSources is List
            ? rawSources.whereType<String>().toList(growable: false)
            : const <String>['bcv', 'paralelo'];
        final rawPivot = descriptor.config['pivotCurrency'];
        final pivot = rawPivot is String && rawPivot.trim().isNotEmpty
            ? rawPivot
            : null;
        return KeyedSubtree(
          key: ValueKey('${descriptor.type.name}-${descriptor.instanceId}'),
          child: ExchangeRateCardWidget(
            currencies: currencies.isEmpty
                ? const <String>['VES', 'EUR']
                : currencies,
            sources: sources.isEmpty
                ? const <String>['bcv', 'paralelo']
                : sources,
            pivotCurrency: pivot,
          ),
        );
      },
      configEditor: (context, descriptor) {
        // Indirección al builder mutable [exchangeRateConfigEditorBuilder].
        // Mantiene `widgets/exchange_rate_card_widget.dart` desacoplado del
        // sheet concreto (vive en `edit/`). Mismo patrón que `quickUse`.
        final builder = exchangeRateConfigEditorBuilder;
        if (builder == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text(
                'Editor no inicializado. Revisa registry_bootstrap.dart.',
              ),
            ),
          );
        }
        return builder(context, descriptor);
      },
    ),
  );
}
