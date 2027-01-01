import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:nitido/app/home/dashboard_widgets/dashboard_scope.dart';
import 'package:nitido/app/home/dashboard_widgets/edit/balance_config_sheet.dart';
import 'package:nitido/app/home/dashboard_widgets/models/dashboard_look.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry.dart';
import 'package:nitido/app/home/dashboard_widgets/services/dashboard_layout_service.dart';
import 'package:nitido/app/home/widgets/balance_history_chart.dart';
import 'package:nitido/app/home/widgets/click_tracker.dart';
import 'package:nitido/app/home/widgets/converted_amount.dart';
import 'package:nitido/app/home/widgets/visible_balance.dart';
import 'package:nitido/core/presentation/button_size.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/account/balance_evolution.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/date.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/currency/currency_display_policy.dart';
import 'package:nitido/core/models/currency/currency_display_policy_resolver.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/date-utils/date_range_buckets.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/choice_pills.dart';
import 'package:nitido/core/presentation/widgets/trending_value.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The money by currency at each moment of the chart and of the pill, and
/// whether a balance was corrected along the period
typedef _History = ({
  List<DateTime?> dates,
  List<Map<String, double>> balances,
  bool isCorrected,
});

/// How to choose between BCV and Paralelo.
enum RateButton { both, single, none }

/// What is shown with the balance, and how.
class BalanceLook {
  const BalanceLook({
    this.isCentered = false,
    this.rateButton = RateButton.both,
    this.buttonSize = ButtonSize.normal,
    this.showEquivalent = true,
    this.showRate = false,
    this.showEye = true,
    this.currencies = const [],
  });

  factory BalanceLook.fromConfig(Map<String, dynamic> config) {
    final currencies = config['currencies'];

    return BalanceLook(
      isCentered: config['align'] == 'center',
      rateButton:
          RateButton.values.asNameMap()[config['rateButton']] ??
          RateButton.both,
      buttonSize: ButtonSize.fromConfig(config['buttonSize']),
      showEquivalent: config['showEquivalent'] != false,
      showRate: config['showRate'] == true,
      showEye: config['showEye'] != false,
      currencies: currencies is List
          ? currencies.whereType<String>().toList(growable: false)
          : const [],
    );
  }

  final bool isCentered;
  final RateButton rateButton;
  final ButtonSize buttonSize;
  final bool showEquivalent;

  /// The price of the dollar that the total uses.
  final bool showRate;

  final bool showEye;

  /// A button for each one, to see the total in it.
  final List<String> currencies;
}

/// The total balance of the visible accounts: in the currency of the
/// [CurrencyDisplayPolicy] with its equivalence in the dual mode, the change
/// along the period and, in the header of the dashboard, its chart.
///
/// The BCV/Paralelo selector is only shown when the policy says so, which is for
/// the pair of dollars and bolivars.
///
/// The pill, the chart and the total come from the same money, so the chart ends
/// at the total and the pill is the change between both ends of the chart.
class TotalBalanceSummaryWidget extends StatefulWidget {
  const TotalBalanceSummaryWidget({
    super.key,
    required this.dateRangeService,
    required this.rateSource,
    required this.onRateSourceChanged,
    this.displayCurrency,
    this.showDeltaPill = true,
    this.showChart = false,
    this.padding = EdgeInsets.zero,
    this.refreshTick = 0,
    this.look = const BalanceLook(),
    this.onCurrencySelected,
  });

  final DatePeriodState dateRangeService;

  /// Fuente de tasas activa (`'bcv'` o `'paralelo'`). El widget no la
  /// persiste por sí mismo — el padre la mantiene en su `State` y la
  /// reescribe en `SettingKey.preferredRateSource` al cambiarla.
  final String rateSource;

  /// Callback invocado cuando el usuario cambia la fuente de tasas vía los
  /// chips internos. El padre debe persistir y propagar el nuevo valor a
  /// otros widgets dependientes.
  final ValueChanged<String> onRateSourceChanged;

  /// Override opcional para el primary line. Cuando `null` se resuelve
  /// desde la policy stream (`policy.primary` o `policy.code`).
  final String? displayCurrency;

  final bool showDeltaPill;

  /// The chart of the balance, from side to side below the texts.
  final bool showChart;

  /// Around the texts, not around the chart.
  final EdgeInsets padding;

  final int refreshTick;

  final BalanceLook look;

  /// Called with the currency of one of the [BalanceLook.currencies].
  final ValueChanged<String>? onCurrencySelected;

  @override
  State<TotalBalanceSummaryWidget> createState() =>
      _TotalBalanceSummaryWidgetState();
}

class _TotalBalanceSummaryWidgetState extends State<TotalBalanceSummaryWidget> {
  late final Stream<CurrencyDisplayPolicy> _policy =
      CurrencyDisplayPolicyResolver.instance.watch();

  late Stream<VisibleBalance> _balance = watchVisibleBalance();

  /// The dates of [_history]. A period like "this month" has other dates when
  /// the month changes, even if the [DatePeriodState] is the same.
  late ((DateTime?, DateTime?), DateTime) _period = _getPeriod();

  late Stream<_History?> _history = _getHistory();

  /// The primary currency, to not ask it again in each frame
  (String, Stream<CurrencyInDB?>)? _currency;

  @override
  void didUpdateWidget(covariant TotalBalanceSummaryWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final isRefresh = oldWidget.refreshTick != widget.refreshTick;

    if (isRefresh) _balance = watchVisibleBalance();

    final period = _getPeriod();

    if (isRefresh ||
        period != _period ||
        oldWidget.showChart != widget.showChart ||
        oldWidget.showDeltaPill != widget.showDeltaPill) {
      _period = period;
      _history = _getHistory();
    }
  }

  ((DateTime?, DateTime?), DateTime) _getPeriod() =>
      (widget.dateRangeService.getDates(), DateTime.now().justDay());

  Stream<_History?> _getHistory() {
    if (!widget.showDeltaPill && !widget.showChart) return Stream.value(null);

    final (start, end) = _period.$1;

    return watchVisibleAccounts().switchMap((accounts) {
      final dates = _historyDates(accounts, start, end);
      if (dates == null) return Stream.value(null);

      return Rx.combineLatest2(
        watchNativeBalanceEvolution(accounts: accounts, dates: dates),
        BalanceCorrectionService.instance.watchAnyBetween(
          accounts.map((account) => account.id),
          start,
          end,
        ),
        (balances, isCorrected) =>
            (dates: dates, balances: balances, isCorrected: isCorrected),
      );
    });
  }

  /// From the start of the period to now, or to its end when it is over. The
  /// last one is null when it is now, to have the same money as the total.
  static List<DateTime?>? _historyDates(
    List<Account> accounts,
    DateTime? start,
    DateTime? end,
  ) {
    final now = DateTime.now();
    final from = start ?? accounts.map((account) => account.date).minOrNull;
    if (accounts.isEmpty || from == null || !from.isBefore(now)) return null;

    final until = end != null && !end.isAfter(now) ? end : null;
    final dates = List<DateTime?>.of(evolutionDates(from, until ?? now))
      ..last = until;

    return dates.length < 2 ? null : dates;
  }

  Future<void> _togglePrivateModeValue({bool showSnackbar = false}) async {
    final privateMode =
        await PrivateModeService.instance.privateModeStream.first;

    await PrivateModeService.instance.setPrivateMode(!privateMode);

    await HapticFeedback.lightImpact();

    if (!mounted) return;

    if (showSnackbar) {
      NitidoSnackbar.success(
        SnackbarParams(
          !privateMode
              ? t.settings.security.private_mode_activated
              : t.settings.security.private_mode_deactivated,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CurrencyDisplayPolicy>(
      stream: _policy,
      builder: (context, policySnap) {
        final policy = policySnap.data;

        // Resolve the primary / secondary currencies. The constructor
        // override (`displayCurrency`) wins for backward-compat with
        // the dashboard registry config.
        final String primary =
            widget.displayCurrency ??
            switch (policy) {
              SingleMode(:final code) => code,
              DualMode(:final primary) => primary,
              null => appStateSettings[SettingKey.preferredCurrency] ?? 'USD',
            };

        if (_currency?.$1 != primary) {
          _currency = (
            primary,
            CurrencyService.instance.getCurrencyByCode(primary),
          );
        }

        return StreamBuilder(
          stream: _balance,
          builder: (context, balanceSnap) => StreamBuilder(
            stream: _history,
            builder: (context, historySnap) => StreamBuilder(
              stream: _currency!.$2,
              builder: (context, currencySnap) => _buildContent(
                context,
                policy: policy,
                primary: primary,
                currency: currencySnap.data?.code == primary
                    ? currencySnap.data
                    : null,
                data: balanceSnap.data,
                history: historySnap.data,
                isLoadingHistory:
                    historySnap.connectionState == ConnectionState.waiting,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required CurrencyDisplayPolicy? policy,
    required String primary,
    required CurrencyInDB? currency,
    required VisibleBalance? data,
    required _History? history,
    required bool isLoadingHistory,
  }) {
    final colors = Theme.of(context).colorScheme;
    final secondary = switch (policy) {
      // With another one chosen for the total, the main one is the other
      DualMode(primary: final main, :final secondary) =>
        secondary == primary ? main : secondary,
      _ => null,
    };
    final look = widget.look;
    final choosesRate = policy is DualMode && policy.showsRateSourceChip;

    ({double total, Set<String> missingCurrencies}) convert(
      Map<String, double> balance, {
      required String to,
      DateTime? date,
    }) => data!.rates.convertAll(
      balance,
      to: to,
      source: widget.rateSource,
      date: date,
      oldestIfMissing: date != null,
    );

    // Each point of the history with the rate of its moment
    final points = data == null || history == null
        ? null
        : [
            for (final (index, balance) in history.balances.indexed)
              convert(balance, to: primary, date: history.dates[index]),
          ];

    final amountStyle = TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w700,
      height: 1.2,
      color: colors.onSurface,
    );
    final smallerAmountStyle = amountStyle.copyWith(
      fontSize: 28,
      color: colors.onSurfaceVariant,
    );

    final texts = Column(
      crossAxisAlignment: look.isCentered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: look.isCentered
                ? WrapAlignment.center
                : WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              _buildLabel(context),
              // Only for the pair of dollars and bolivars
              if (choosesRate && look.rateButton != RateButton.none)
                _buildRateButton(),
            ],
          ),
        ),
        if (data != null && look.currencies.length > 1)
          _buildCurrencyButtons(data, primary),
        if (data == null || policy == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Skeletonizer(child: Bone(width: 160, height: 40)),
          )
        else ...[
          ConvertedAmountText(
            amount: convert(data.balance, to: primary),
            currencyCode: primary,
            integerStyle: amountStyle,
            currencyStyle: smallerAmountStyle,
            decimalsStyle: smallerAmountStyle,
          ),
          // Single modes never show an equivalence
          if (secondary != null && look.showEquivalent)
            ConvertedAmountText(
              amount: convert(data.balance, to: secondary),
              currencyCode: secondary,
              prefix: '= ',
              integerStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
        if (look.showRate && choosesRate && data != null)
          _buildRate(context, data.rates),
        if (widget.showDeltaPill && points != null)
          _buildChange(context, history!, points, currency),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SuccessiveTapDetector(
          delayTrackingAfterGoal: 4000,
          onClickGoalReached: () => _togglePrivateModeValue(showSnackbar: true),
          child: Padding(padding: widget.padding, child: texts),
        ),
        if (widget.showChart) ...[
          const SizedBox(height: 12),
          if (points != null)
            BalanceHistoryChart(
              values: [for (final point in points) point.total],
              dates: history!.dates,
              currency: currency,
            )
          else if (data == null || isLoadingHistory)
            const SizedBox(height: BalanceHistoryChart.defaultHeight),
        ],
      ],
    );
  }

  Widget _buildRateButton() {
    final look = widget.look;
    final sources = [RateSource.bcv, RateSource.paralelo];

    void choose(String source) {
      if (source != widget.rateSource) widget.onRateSourceChanged(source);
    }

    if (look.rateButton == RateButton.single) {
      final current = sources.firstWhere(
        (source) => source.dbValue == widget.rateSource,
        orElse: () => sources.first,
      );
      final other = sources.firstWhere((source) => source != current);

      return ChoicePills<String>(
        framed: true,
        size: look.buttonSize,
        options: [
          ChoicePill(
            current.dbValue,
            current.displayName,
            trailingIcon: Icons.swap_horiz_rounded,
          ),
        ],
        selected: current.dbValue,
        onSelected: (_) => choose(other.dbValue),
      );
    }

    return ChoicePills<String>(
      framed: true,
      size: look.buttonSize,
      options: [
        for (final source in sources)
          ChoicePill(source.dbValue, source.displayName),
      ],
      selected: widget.rateSource,
      onSelected: choose,
    );
  }

  /// Only the currencies that can be converted
  Widget _buildCurrencyButtons(VisibleBalance data, String selected) {
    final currencies = [
      for (final code in widget.look.currencies)
        if (data.rates
            .convertAll({code: 1}, to: 'USD', source: widget.rateSource)
            .missingCurrencies
            .isEmpty)
          code,
    ];
    if (currencies.length < 2) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: ChoicePills<String>(
        size: widget.look.buttonSize,
        options: [for (final code in currencies) ChoicePill(code, code)],
        selected: selected,
        onSelected: (code) => widget.onCurrencySelected?.call(code),
      ),
    );
  }

  Widget _buildRate(BuildContext context, ExchangeRateTable rates) {
    final source = RateSource.fromDb(widget.rateSource);
    final rate = rates.marketRate(source, from: 'USD', to: 'VES');
    if (rate == null) return const SizedBox.shrink();

    final amount = NumberFormat.decimalPatternDigits(
      decimalDigits: 2,
    ).format(rate);

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        '1 USD = $amount VES · ${source.displayName}',
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            Translations.of(context).home.total_balance.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: color,
            ),
          ),
        ),
        if (widget.look.showEye)
          StreamBuilder(
            stream: PrivateModeService.instance.privateModeStream,
            initialData: false,
            builder: (context, snapshot) => IconButton(
              tooltip: Translations.of(context).settings.security.private_mode,
              visualDensity: VisualDensity.compact,
              color: color,
              iconSize: 16,
              icon: Icon(
                snapshot.data!
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
              ),
              onPressed: _togglePrivateModeValue,
            ),
          ),
      ],
    );
  }

  /// The change along the period, and its name. With a correction of a balance
  /// in it, the difference is not money that was earned or spent: only the name.
  Widget _buildChange(
    BuildContext context,
    _History history,
    List<({double total, Set<String> missingCurrencies})> points,
    CurrencyInDB? currency,
  ) {
    final (start, end) = _period.$1;
    // The whole history has no beginning to compare with
    if (start == null || end == null) return _periodText(context);

    final first = points.first;
    final last = points.last;
    final canCompare =
        first.missingCurrencies.isEmpty && last.missingCurrencies.isEmpty;
    // Without money before there is nothing to compare with
    final fromNothing = first.total.abs() < 1e-8;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        alignment: widget.look.isCentered
            ? WrapAlignment.center
            : WrapAlignment.start,
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (canCompare && !fromNothing && !history.isCorrected)
            TrendingValue(
              value: last.total - first.total,
              valueCurrency: currency,
              percentage: (last.total - first.total) / first.total.abs(),
            ),
          _periodName(context),
        ],
      ),
    );
  }

  Widget _periodText(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: _periodName(context),
  );

  Widget _periodName(BuildContext context) => Text(
    widget.dateRangeService.getText(context),
    style: TextStyle(
      fontSize: 13,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

/// Registra el spec del widget `totalBalanceSummary`.
void registerTotalBalanceSummaryWidget() {
  DashboardWidgetRegistry.instance.register(
    DashboardWidgetSpec(
      type: WidgetType.totalBalanceSummary,
      displayName: (ctx) => Translations.of(
        ctx,
      ).home.dashboard_widgets.total_balance_summary.name,
      description: (ctx) => Translations.of(
        ctx,
      ).home.dashboard_widgets.total_balance_summary.description,
      icon: Icons.account_balance_wallet_rounded,
      defaultSize: WidgetSize.fullWidth,
      allowedSizes: const <WidgetSize>{WidgetSize.medium, WidgetSize.fullWidth},
      defaultConfig: headerBalanceConfig,
      isFullBleed: isHeaderBalance,
      recommendedFor: const <String>{
        'track_expenses',
        'save_usd',
        'reduce_debt',
        'budget',
      },
      builder: (context, descriptor, {required editing}) {
        final scope = DashboardScope.of(context);
        final cfgCurrency = descriptor.config['displayCurrency'];
        final cfgShowDelta = descriptor.config['showDeltaPill'];
        final isHeader = isHeaderBalance(descriptor);
        final cfgShowChart = descriptor.config['showChart'];

        final balance = TotalBalanceSummaryWidget(
          dateRangeService: scope.dateRangeService,
          rateSource: scope.rateSource,
          onRateSourceChanged: scope.onRateSourceChanged,
          refreshTick: scope.refreshTick,
          displayCurrency: cfgCurrency is String ? cfgCurrency : null,
          showDeltaPill: cfgShowDelta is bool ? cfgShowDelta : true,
          showChart: cfgShowChart is bool ? cfgShowChart : false,
          padding: isHeader
              ? const EdgeInsets.symmetric(horizontal: 16)
              : const EdgeInsets.fromLTRB(16, 8, 8, 16),
          look: BalanceLook.fromConfig(descriptor.config),
          onCurrencySelected: (code) => DashboardLayoutService.instance
              .mergeConfig(descriptor.instanceId, {'displayCurrency': code}),
        );

        return KeyedSubtree(
          key: ValueKey('${descriptor.type.name}-${descriptor.instanceId}'),
          child: isHeader
              ? balance
              : DecoratedBox(
                  decoration: cardSurfaceDecoration(context),
                  child: Material(
                    type: MaterialType.transparency,
                    child: balance,
                  ),
                ),
        );
      },
      configEditor: (context, descriptor) =>
          BalanceConfigSheet(descriptor: descriptor),
    ),
  );
}
