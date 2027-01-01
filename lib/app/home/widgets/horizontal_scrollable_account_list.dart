import 'package:flutter/material.dart';
import 'package:nitido/app/accounts/account_form.dart';
import 'package:nitido/app/accounts/details/account_details.dart';
import 'package:nitido/app/home/widgets/account_balance_builder.dart';
import 'package:nitido/app/home/widgets/account_equivalent.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/responsive/responsive_row_column.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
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
    this.figures = defaultAccountFigures,
  });

  final DatePeriodState dateRangeService;

  /// When non-null, only the accounts whose id is contained in this list are
  /// rendered. Passed by the dashboard so Hidden Mode can remove savings
  /// accounts from the carousel without having to touch the internal stream.
  final List<String>? visibleAccountIds;

  /// The balances are read again when it changes.
  final int refreshTick;

  final AccountFigures figures;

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
    final primary = Theme.of(context).colorScheme.primary;

    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        // The dashboard has the margins, and the cards scroll over them up to
        // the edge of the screen
        clipBehavior: Clip.none,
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

            // All as tall as the tallest one
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  for (final account in accounts)
                    AccountBalanceBuilder(
                      key: ValueKey(account.id),
                      account: account,
                      startDate: widget.dateRangeService.startDate,
                      endDate: widget.dateRangeService.endDate,
                      refreshTick: widget.refreshTick,
                      builder: (context, balance, variation) => _AccountCard(
                        account: account,
                        balance: balance,
                        variation: variation,
                        figures: widget.figures,
                      ),
                    ),
                  _CarouselCard(
                    onTap: () => RouteUtils.pushRoute(const AccountFormPage()),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 4,
                      children: [
                        Icon(Icons.add_rounded, color: primary),
                        Text(
                          t.account.form.create,
                          style: Theme.of(
                            context,
                          ).textTheme.labelLarge!.copyWith(color: primary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A card of the carousel.
class _CarouselCard extends StatelessWidget {
  const _CarouselCard({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: cardSurfaceDecoration(context),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(getCardBorderRadius()),
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.account,
    required this.balance,
    required this.variation,
    required this.figures,
  });

  final Account account;
  final Stream<double> balance;
  final Stream<double> variation;
  final AccountFigures figures;

  @override
  Widget build(BuildContext context) {
    return _CarouselCard(
      onTap: () => RouteUtils.pushRoute(
        AccountDetailsPage(
          account: account,
          accountIconHeroTag: 'dashboard-page__account-icon-${account.id}',
        ),
      ),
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
                      stream: balance,
                      builder: (context, snapshot) {
                        final amount = snapshot.data;

                        if (amount == null) {
                          return const Skeletonizer(
                            child: Bone(width: 80, height: 20),
                          );
                        }

                        return CurrencyDisplayer(
                          amountToConvert: amount,
                          currency: account.currency,
                          compactView: amount >= 10000000,
                          integerStyle: Theme.of(context).textTheme.titleMedium!
                              .copyWith(fontWeight: FontWeight.w600),
                        );
                      },
                    ),
                    if (figures.change) ...[
                      const SizedBox(width: 8),
                      StreamBuilder(
                        stream: variation,
                        // Nothing until it is known, or with no money before
                        builder: (context, snapshot) => TrendingValue(
                          percentage: snapshot.data,
                          showPercentageDecimals: false,
                          filled: false,
                        ),
                      ),
                    ],
                  ],
                ),
                if (figures.equivalent)
                  AccountEquivalent(account: account, balance: balance),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
