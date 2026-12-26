import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rxdart/rxdart.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:nitido/app/home/dashboard_widgets/dashboard_scope.dart';
import 'package:nitido/app/home/dashboard_widgets/models/widget_descriptor.dart';
import 'package:nitido/app/home/dashboard_widgets/registry.dart';
import 'package:nitido/app/home/widgets/balance_delta_pill.dart';
import 'package:nitido/app/home/widgets/click_tracker.dart';
import 'package:nitido/app/home/widgets/converted_amount.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/currency/currency_display_policy.dart';
import 'package:nitido/core/models/currency/currency_display_policy_resolver.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/widgets/tappable.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Phase 6 of `currency-modes-rework`: the widget now derives its layout
/// from the [CurrencyDisplayPolicy] stream — for [SingleMode] it renders a
/// single primary line in `policy.code`; for [DualMode] it renders the
/// primary line in `policy.primary` plus a secondary equivalence line in
/// `policy.secondary`.
///
/// The BCV/Paralelo chip is gated by `policy.showsRateSourceChip` (true
/// only for the unordered `{USD, VES}` dual pair) so changing modes in
/// Settings hides/reveals the chip without an app reload.
///
/// `displayCurrency` constructor param is preserved for layout overrides
/// (the dashboard registry still wires it through `descriptor.config`),
/// but in practice the policy stream takes precedence — when null the
/// widget reads `policy.primary` (or `policy.code`).
class TotalBalanceSummaryWidget extends StatefulWidget {
  const TotalBalanceSummaryWidget({
    super.key,
    required this.dateRangeService,
    required this.rateSource,
    required this.onRateSourceChanged,
    this.displayCurrency,
    this.showDeltaPill = true,
    this.alignStart = true,
    this.refreshTick = 0,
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

  final bool alignStart;

  final int refreshTick;

  @override
  State<TotalBalanceSummaryWidget> createState() =>
      _TotalBalanceSummaryWidgetState();
}

class _TotalBalanceSummaryWidgetState extends State<TotalBalanceSummaryWidget> {
  /// The money that there is now in each currency, and the rates to convert it.
  /// Every total comes from here, so another currency or another market do not
  /// need more queries.
  late Stream<({Map<String, double> balance, ExchangeRateTable rates})>
  _balance = _getBalance();

  /// The dates of [_balanceVariation]. A period like "this month" has other
  /// dates when the month changes, even if the [DatePeriodState] is the same.
  late (DateTime?, DateTime?) _dates = widget.dateRangeService.getDates();

  late Stream<double> _balanceVariation = _getBalanceVariation();

  @override
  void didUpdateWidget(covariant TotalBalanceSummaryWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    final isRefresh = oldWidget.refreshTick != widget.refreshTick;

    if (isRefresh) _balance = _getBalance();

    final dates = widget.dateRangeService.getDates();

    if (isRefresh || dates != _dates) {
      _dates = dates;
      _balanceVariation = _getBalanceVariation();
    }
  }

  Stream<List<Account>> _visibleAccountsStream() {
    return Rx.combineLatest2<List<Account>, List<String>, List<Account>>(
      AccountService.instance.getAccounts(
        predicate: (acc, curr) => acc.closingDate.isNull(),
      ),
      HiddenModeService.instance.visibleAccountIdsStream,
      (accounts, visibleIds) {
        final visibleSet = visibleIds.toSet();
        return accounts
            .where((a) => visibleSet.contains(a.id))
            .toList(growable: false);
      },
    ).distinct(
      // Every transaction makes the accounts emit again
      (a, b) => const ListEquality<(String, DateTime)>().equals(
        [for (final account in a) (account.id, account.date)],
        [for (final account in b) (account.id, account.date)],
      ),
    );
  }

  Stream<({Map<String, double> balance, ExchangeRateTable rates})>
  _getBalance() => Rx.combineLatest2(
    _visibleAccountsStream().switchMap(
      (accounts) => AccountService.instance.getNativeBalances(
        accountIds: accounts.map((account) => account.id),
      ),
    ),
    ExchangeRateService.instance.watchRates(),
    (balance, rates) => (balance: balance, rates: rates),
  );

  Stream<double> _getBalanceVariation() => _visibleAccountsStream().switchMap(
    (accounts) => AccountService.instance.getAccountsMoneyVariation(
      accounts: accounts,
      startDate: _dates.$1,
      endDate: _dates.$2,
      convertToPreferredCurrency: true,
    ),
  );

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

  Widget _buildRateChip(BuildContext context, String source, String label) {
    final isSelected = widget.rateSource == source;
    final colors = AppColors.of(context);
    return GestureDetector(
      onTap: () {
        if (widget.rateSource == source) return;
        widget.onRateSourceChanged(source);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? colors.onHeader.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colors.onHeader.withValues(alpha: isSelected ? 0.4 : 0.15),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: colors.onHeader.withValues(alpha: isSelected ? 0.9 : 0.5),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final crossAxis = widget.alignStart
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.center;
    final mainAxis = widget.alignStart
        ? MainAxisAlignment.start
        : MainAxisAlignment.center;

    return SuccessiveTapDetector(
      delayTrackingAfterGoal: 4000,
      onClickGoalReached: () => _togglePrivateModeValue(showSnackbar: true),
      child: StreamBuilder<CurrencyDisplayPolicy>(
        stream: CurrencyDisplayPolicyResolver.instance.watch(),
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
          final String? secondary = switch (policy) {
            DualMode(:final secondary) => secondary,
            _ => null,
          };
          final showsChip = policy is DualMode && policy.showsRateSourceChip;

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: crossAxis,
            spacing: 2,
            children: [
              Row(
                mainAxisAlignment: mainAxis,
                spacing: 4,
                children: [
                  Text(
                    t.home.total_balance,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.of(context).onHeaderMuted,
                    ),
                  ),
                  Tappable(
                    bgColor: Colors.transparent,
                    shape: const CircleBorder(),
                    onTap: () => _togglePrivateModeValue(),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: StreamBuilder(
                        stream: PrivateModeService.instance.privateModeStream,
                        initialData: false,
                        builder: (context, snapshot) {
                          return Icon(
                            snapshot.data!
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            size: 16,
                            color: AppColors.of(context).onHeaderMuted,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),

              // ----- RATE SOURCE SELECTOR (BCV / Paralelo) -----
              // Phase 6.5/6.7: only render when the policy says so. This
              // covers the unordered USD+VES dual case AND removes the
              // chip from any single mode / non-VES dual mode.
              if (showsChip) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: mainAxis,
                  children: [
                    _buildRateChip(context, 'bcv', 'BCV'),
                    const SizedBox(width: 4),
                    _buildRateChip(context, 'paralelo', 'Par'),
                  ],
                ),
              ],

              // ----- PRIMARY BALANCE -----
              const SizedBox(height: 2),
              StreamBuilder(
                key: const ValueKey('balance'),
                stream: _balance,
                builder: (context, snapshot) {
                  final data = snapshot.data;

                  if (data == null || policy == null) {
                    return const Skeletonizer(
                      child: Bone(width: 90, height: 40),
                    );
                  }

                  ConvertedAmount totalIn(String currency) =>
                      data.rates.convertAll(
                        data.balance,
                        to: currency,
                        source: widget.rateSource,
                      );

                  final colors = AppColors.of(context);
                  final total = totalIn(primary);

                  final double integerFontSize =
                      total.total >= 100000000 &&
                          BreakPoint.of(
                            context,
                          ).isSmallerOrEqualTo(BreakpointID.xs)
                      ? 32
                      : 42;

                  return Column(
                    crossAxisAlignment: crossAxis,
                    spacing: 2,
                    children: [
                      ConvertedAmountText(
                        amount: total,
                        currencyCode: primary,
                        integerStyle: TextStyle(
                          fontSize: integerFontSize,
                          fontWeight: FontWeight.w200,
                          letterSpacing: -0.5,
                          color: colors.onHeader,
                        ),
                        currencyStyle: TextStyle(
                          fontSize: integerFontSize,
                          fontWeight: FontWeight.w600,
                          color: colors.onHeader,
                          letterSpacing: 4,
                        ),
                      ),

                      // ----- SECONDARY EQUIVALENCE -----
                      // Phase 6.2: only for DualMode. Single modes never show
                      // a secondary equivalence (the chip is also hidden).
                      if (secondary != null)
                        ConvertedAmountText(
                          amount: totalIn(secondary),
                          currencyCode: secondary,
                          prefix: '= ',
                          integerStyle: TextStyle(
                            color: colors.onHeaderSubtle,
                            fontSize: 14,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                    ],
                  );
                },
              ),

              //  ----- BALANCE TRENDING VALUE DURING THE SELECTED PERIOD -----
              if (widget.showDeltaPill &&
                  widget.dateRangeService.startDate != null &&
                  widget.dateRangeService.endDate != null)
                StreamBuilder(
                  key: const ValueKey('balance-variation'),
                  stream: _balanceVariation,
                  builder: (context, snapshot) {
                    // There was no money before to compare with
                    if (snapshot.data?.isNaN ?? false) {
                      return const SizedBox.shrink();
                    }

                    return Skeletonizer(
                      enabled: !snapshot.hasData,
                      child: BalanceDeltaPill(percentage: snapshot.data ?? 0),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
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
      defaultConfig: const <String, dynamic>{
        'displayCurrency': null,
        'showDeltaPill': true,
      },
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
        return KeyedSubtree(
          key: ValueKey('${descriptor.type.name}-${descriptor.instanceId}'),
          child: TotalBalanceSummaryWidget(
            dateRangeService: scope.dateRangeService,
            rateSource: scope.rateSource,
            onRateSourceChanged: scope.onRateSourceChanged,
            refreshTick: scope.refreshTick,
            displayCurrency: cfgCurrency is String ? cfgCurrency : null,
            showDeltaPill: cfgShowDelta is bool ? cfgShowDelta : true,
            alignStart: false,
          ),
        );
      },
    ),
  );
}
