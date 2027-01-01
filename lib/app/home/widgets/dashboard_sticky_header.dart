import 'package:flutter/material.dart';
import 'package:nitido/app/home/widgets/converted_amount.dart';
import 'package:nitido/app/home/widgets/visible_balance.dart';
import 'package:nitido/core/models/currency/currency_display_policy_resolver.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:rxdart/rxdart.dart';

/// The balance and the period, over the dashboard once the top of it has been
/// scrolled. Tap it to go back there.
class DashboardStickyHeader extends StatefulWidget {
  const DashboardStickyHeader({
    super.key,
    required this.controller,
    required this.period,
    required this.rateSource,
    required this.refreshTick,
    this.currency,
  });

  final ScrollController controller;
  final DatePeriodState period;
  final String rateSource;
  final int refreshTick;

  /// Instead of the main one of the user.
  final String? currency;

  /// Where the big balance is already out of the screen.
  static const showsFrom = 160.0;

  @override
  State<DashboardStickyHeader> createState() => _DashboardStickyHeaderState();
}

class _DashboardStickyHeaderState extends State<DashboardStickyHeader> {
  late var _data = _getData();

  Stream<(VisibleBalance, String)> _getData() => Rx.combineLatest2(
    watchVisibleBalance(),
    CurrencyDisplayPolicyResolver.instance.watch(),
    (balance, policy) => (balance, policy.displayCurrencies().first),
  );

  @override
  void didUpdateWidget(DashboardStickyHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTick != widget.refreshTick) _data = _getData();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, child) {
      final isShown =
          widget.controller.hasClients &&
          widget.controller.offset > DashboardStickyHeader.showsFrom;

      return IgnorePointer(
        ignoring: !isShown,
        child: ExcludeSemantics(
          excluding: !isShown,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: isShown ? 1 : 0,
            child: child,
          ),
        ),
      );
    },
    child: _buildBar(context),
  );

  Widget _buildBar(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: theme.scaffoldBackgroundColor,
      shape: Border(
        bottom: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        onTap: () => widget.controller.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: StreamBuilder(
                  stream: _data,
                  builder: (context, snapshot) {
                    final data = snapshot.data;
                    if (data == null) return const SizedBox(height: 27);

                    final (balance, primary) = data;
                    final currency = widget.currency ?? primary;

                    return ConvertedAmountText(
                      amount: balance.rates.convertAll(
                        balance.balance,
                        to: currency,
                        source: widget.rateSource,
                      ),
                      currencyCode: currency,
                      integerStyle: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: Text(
                  widget.period.getText(context),
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
