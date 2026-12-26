import 'package:flutter/material.dart';
import 'package:nitido/app/accounts/account_form.dart';
import 'package:nitido/app/accounts/details/account_details.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/responsive/responsive_row_column.dart';
import 'package:nitido/core/presentation/styles/borders.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/tappable.dart';
import 'package:nitido/core/presentation/widgets/trending_value.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:skeletonizer/skeletonizer.dart';

bool _useSmallLayout(BuildContext context) =>
    BreakPoint.of(context).isSmallerThan(BreakpointID.lg);

class HorizontalScrollableAccountList extends StatefulWidget {
  const HorizontalScrollableAccountList({
    super.key,
    required this.dateRangeService,
    this.visibleAccountIds,
    this.refreshTick = 0,
  });

  final DatePeriodState dateRangeService;

  /// When non-null, only the accounts whose id is contained in this list are
  /// rendered. Passed by the dashboard so Hidden Mode can remove savings
  /// accounts from the carousel without having to touch the internal stream.
  final List<String>? visibleAccountIds;

  /// The balances are read again when it changes.
  final int refreshTick;

  @override
  State<HorizontalScrollableAccountList> createState() =>
      _HorizontalScrollableAccountListState();
}

class _HorizontalScrollableAccountListState
    extends State<HorizontalScrollableAccountList> {
  final Stream<List<Account>> _accounts = AccountService.instance.getAccounts(
    predicate: (acc, curr) => acc.closingDate.isNull(),
  );

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final borderRadius = BorderRadius.circular(getCardBorderRadius());

    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: StreamBuilder(
          stream: _accounts,
          builder: (context, snapshot) {
            final allAccounts = snapshot.data ?? const <Account>[];
            final visibleIds = widget.visibleAccountIds;
            // null = Hidden Mode stream not ready yet. Render nothing rather
            // than falling back to `allAccounts`, which would leak saving
            // accounts for the first frame before the lock state resolves.
            final accounts = visibleIds == null
                ? const <Account>[]
                : allAccounts
                      .where((a) => visibleIds.contains(a.id))
                      .toList(growable: false);

            return Row(
              children: [
                for (final account in accounts)
                  _AccountCard(
                    key: ValueKey(account.id),
                    account: account,
                    startDate: widget.dateRangeService.startDate,
                    endDate: widget.dateRangeService.endDate,
                    refreshTick: widget.refreshTick,
                  ),
                // Add account card
                Opacity(
                  opacity: 0.6,
                  child: SizedBox(
                    width: 200,
                    // Height of a normal account card minus the border width of this card
                    height: (_useSmallLayout(context) ? 127.3 : 76) - 2,
                    child: Tappable(
                      onTap: () {
                        RouteUtils.pushRoute(const AccountFormPage());
                      },
                      shape: RoundedRectangleBorder(
                        borderRadius: borderRadius,
                        side: BorderSide(
                          width: 2,
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                      child: Card(
                        elevation: 0,
                        color: Colors.transparent,
                        margin: const EdgeInsets.all(0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 4,
                          children: [
                            Text(t.account.form.create),
                            const Icon(Icons.add),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AccountCard extends StatefulWidget {
  const _AccountCard({
    super.key,
    required this.account,
    required this.startDate,
    required this.endDate,
    required this.refreshTick,
  });

  final Account account;
  final DateTime? startDate;
  final DateTime? endDate;
  final int refreshTick;

  @override
  State<_AccountCard> createState() => _AccountCardState();
}

class _AccountCardState extends State<_AccountCard> {
  late Stream<double> _balance = _getBalance();
  late Stream<double> _variation = _getVariation();

  Stream<double> _getBalance() =>
      AccountService.instance.getAccountMoney(account: widget.account);

  Stream<double> _getVariation() =>
      AccountService.instance.getAccountsMoneyVariation(
        accounts: [widget.account],
        startDate: widget.startDate,
        endDate: widget.endDate,
        convertToPreferredCurrency: false,
      );

  @override
  void didUpdateWidget(_AccountCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    final accountChanged =
        oldWidget.refreshTick != widget.refreshTick ||
        oldWidget.account.currencyId != widget.account.currencyId ||
        oldWidget.account.date != widget.account.date;

    if (accountChanged) _balance = _getBalance();

    if (accountChanged ||
        oldWidget.startDate != widget.startDate ||
        oldWidget.endDate != widget.endDate) {
      _variation = _getVariation();
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = widget.account;
    final borderRadius = BorderRadius.circular(getCardBorderRadius());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    final cardContent = Tappable(
      onTap: () => RouteUtils.pushRoute(
        AccountDetailsPage(
          account: account,
          accountIconHeroTag: 'dashboard-page__account-icon-${account.id}',
        ),
      ),
      bgColor: isDark ? Colors.transparent : Theme.of(context).cardColor,
      borderRadius: borderRadius,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ResponsiveRowColumn(
          direction: _useSmallLayout(context) ? Axis.vertical : Axis.horizontal,
          columnCrossAxisAlignment: CrossAxisAlignment.start,
          columnSpacing: 8,
          rowSpacing: 16,
          children: [
            ResponsiveRowColumnItem(
              child: Hero(
                tag: 'dashboard-page__account-icon-${account.id}',
                child: account.displayIcon(context, size: 28),
              ),
            ),
            ResponsiveRowColumnItem(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Row(
                    children: [
                      StreamBuilder(
                        stream: _balance,
                        builder: (context, snapshot) {
                          final balance = snapshot.data;

                          if (balance == null) {
                            return const Skeletonizer(
                              child: Bone(width: 80, height: 20),
                            );
                          }

                          return CurrencyDisplayer(
                            amountToConvert: balance,
                            currency: account.currency,
                            compactView: balance >= 10000000,
                            integerStyle: Theme.of(context)
                                .textTheme
                                .titleMedium!
                                .copyWith(fontWeight: FontWeight.w600),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      StreamBuilder(
                        stream: _variation,
                        builder: (context, snapshot) {
                          final variation = snapshot.data;

                          // Not known yet, or no money before to compare with
                          if (variation == null || variation.isNaN) {
                            return const SizedBox.shrink();
                          }

                          return TrendingValue(
                            percentage: variation,
                            decimalDigits: 0,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (isDark) {
      return Container(
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.08),
          borderRadius: borderRadius,
          border: Border.all(color: primary.withValues(alpha: 0.1), width: 0.5),
        ),
        child: cardContent,
      );
    } else {
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: boxShadowGeneral(context),
        ),
        child: Card(
          margin: const EdgeInsets.only(right: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          child: cardContent,
        ),
      );
    }
  }
}
