import 'package:flutter/material.dart';
import 'package:nitido/app/accounts/account_form.dart';
import 'package:nitido/app/accounts/details/account_details.dart';
import 'package:nitido/app/home/widgets/account_balance_builder.dart';
import 'package:nitido/app/home/widgets/account_equivalent.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/trending_value.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// The accounts, one per row, in a card of the dashboard.
class AccountListCard extends StatefulWidget {
  const AccountListCard({
    super.key,
    required this.dateRangeService,
    this.visibleAccountIds,
    this.refreshTick = 0,
    this.figures = defaultAccountFigures,
  });

  final DatePeriodState dateRangeService;

  /// Only these accounts are shown, to keep the savings out while Hidden Mode
  /// is locked. None is shown while they are not known.
  final List<String>? visibleAccountIds;

  /// The balances are read again when it changes.
  final int refreshTick;

  final AccountFigures figures;

  @override
  State<AccountListCard> createState() => _AccountListCardState();
}

class _AccountListCardState extends State<AccountListCard> {
  final Stream<List<Account>> _accounts = AccountService.instance.getAccounts(
    predicate: (acc, curr) => acc.closingDate.isNull(),
  );

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder(
      stream: _accounts,
      builder: (context, snapshot) {
        final visibleIds = widget.visibleAccountIds;
        final accounts = visibleIds == null
            ? null
            : snapshot.data
                  ?.where((account) => visibleIds.contains(account.id))
                  .toList(growable: false);

        return CardWithHeader(
          title: t.home.my_accounts,
          headerAction: CardHeaderAction(
            text: t.account.form.create,
            icon: Icons.add_rounded,
            onTap: () => RouteUtils.pushRoute(const AccountFormPage()),
          ),
          bodyPadding: const EdgeInsets.only(bottom: 6),
          body: accounts == null
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Skeletonizer(child: Bone(width: 160, height: 36)),
                )
              : accounts.isEmpty
              ? SizedBox(
                  width: double.infinity,
                  child: NoResults(
                    showIllustration: false,
                    icon: Icons.account_balance_wallet_outlined,
                    description: t.home.no_accounts,
                  ),
                )
              : Column(
                  children: [
                    for (final account in accounts)
                      AccountBalanceBuilder(
                        key: ValueKey(account.id),
                        account: account,
                        startDate: widget.dateRangeService.startDate,
                        endDate: widget.dateRangeService.endDate,
                        refreshTick: widget.refreshTick,
                        builder: (context, balance, variation) => _AccountRow(
                          account: account,
                          // One per card, there can be several on the screen
                          heroTag:
                              'dashboard-account-${identityHashCode(this)}-'
                              '${account.id}',
                          balance: balance,
                          variation: variation,
                          figures: widget.figures,
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.account,
    required this.heroTag,
    required this.balance,
    required this.variation,
    required this.figures,
  });

  final Account account;
  final String heroTag;
  final Stream<double> balance;
  final Stream<double> variation;
  final AccountFigures figures;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => RouteUtils.pushRoute(
        AccountDetailsPage(account: account, accountIconHeroTag: heroTag),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            spacing: 12,
            children: [
              Hero(tag: heroTag, child: account.displayIcon(context, size: 22)),
              // Never cut: the name takes the lines that it needs
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (figures.currency)
                      Text(
                        // Only the savings accounts are told apart
                        account.type == AccountType.saving
                            ? '${account.currencyId} · ${account.type.title(context)}'
                            : account.currencyId,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.45,
                ),
                child: _buildFigures(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFigures(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisSize: MainAxisSize.min,
    children: [
      StreamBuilder(
        stream: balance,
        builder: (context, snapshot) {
          final amount = snapshot.data;

          if (amount == null) {
            return const Skeletonizer(child: Bone(width: 80, height: 20));
          }

          return FittedBox(
            fit: BoxFit.scaleDown,
            child: CurrencyDisplayer(
              amountToConvert: amount,
              currency: account.currency,
              compactView: amount.abs() >= 1e7,
              integerStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          );
        },
      ),
      if (figures.equivalent)
        AccountEquivalent(account: account, balance: balance),
      if (figures.change)
        StreamBuilder(
          stream: variation,
          // Nothing until it is known, or with no money before
          builder: (context, snapshot) => TrendingValue(
            percentage: snapshot.data,
            showPercentageDecimals: false,
            filled: false,
            fontSize: 12,
          ),
        ),
    ],
  );
}
