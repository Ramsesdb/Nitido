// ignore_for_file: prefer_single_quotes

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/debts/components/add_register_to_debt_modal.dart';
import 'package:nitido/app/debts/debt_form_page.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/transactions/transaction_details.page.dart';
import 'package:nitido/app/transactions/widgets/transaction_list.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_tile.dart';
import 'package:nitido/core/database/services/debts/debt_service.dart';
import 'package:nitido/core/extensions/date.extensions.dart';
import 'package:nitido/core/extensions/padding.extension.dart';
import 'package:nitido/core/models/debt/debt.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/animated_progress_bar.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/ui_number_formatter.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/visible_filters_builder.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/supported_icon/supported_icon_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';

class DebtDetailsPage extends StatelessWidget {
  const DebtDetailsPage({super.key, required this.debtInitialData});

  final Debt debtInitialData;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder(
      stream: DebtService.instance.getDebtById(debtInitialData.id),
      initialData: debtInitialData,
      builder: (context, asyncSnapshot) {
        final debt = asyncSnapshot.data ?? debtInitialData;

        return PageFramework(
          title: debt.name,

          appBarActions: [
            IconButton(
              icon: Icon(
                Icons.delete_outline_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
              onPressed: () async {
                final confirmed = await confirmDialog(
                  context,
                  dialogTitle: t.debts.actions.delete.warning_header,
                  contentParagraphs: [
                    Text(t.debts.actions.delete.warning_text),
                  ],
                  showCancelButton: true,
                  icon: Icons.delete_forever_rounded,
                );
                if (confirmed != true) return;
                try {
                  await DebtService.instance.deleteDebt(debt.id);
                  NitidoSnackbar.success(
                    SnackbarParams(t.general.delete_success),
                  );
                  if (context.mounted) Navigator.of(context).pop();
                } catch (e) {
                  NitidoSnackbar.error(SnackbarParams.fromError(e));
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                RouteUtils.pushRoute(DebtFormPage(debt: debt));
              },
            ),
          ],
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.add_link_rounded),
            label: Text(t.debts.actions.add_register.fab_label),
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => AddMoneyTransactionToDebtModal(debt: debt),
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, debt: debt),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  t.transaction.display(n: 20),
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: VisibleFiltersBuilder(
                  filters: TransactionFilterSet(debtId: debt.id),
                  builder: (context, filters) => TransactionListComponent(
                    filters: filters,
                    listPadding: EdgeInsets.only(
                      bottom: 64,
                    ).withSafeBottom(context),
                    onEmptyList: NoResults(
                      showIllustration: false,
                      icon: Icons.receipt_long_outlined,
                      description: t.debts.details.no_transactions,
                    ),
                    isScrollable: true,
                    showGroupDivider: false,
                    tileBuilder: (transaction) {
                      final heroTag =
                          'debt-${debt.id}-transaction-${transaction.id}';

                      return TransactionListTile(
                        transaction: transaction,
                        heroTag: heroTag,
                        onTap: () {
                          RouteUtils.pushRoute(
                            TransactionDetailsPage(
                              transaction: transaction,
                              heroTag: heroTag,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, {required Debt debt}) {
    final t = Translations.of(context);
    return StreamBuilder(
      stream: Rx.combineLatest2(
        DebtService.instance.getDebtRemainingAmount(debt),
        DebtService.instance.getDebtTotalAmount(debt),
        (remaining, total) => (remaining: remaining, total: total),
      ),
      builder: (context, snapshot) {
        // Without the movements the card would show wrong amounts
        final data = snapshot.data;
        if (data == null) return const SizedBox.shrink();

        final remainingAmount = data.remaining;
        final totalAmount = data.total;
        final collectedAmount = totalAmount - remainingAmount;
        final progress = totalAmount <= 0 ? 0.0 : collectedAmount / totalAmount;

        final color = debt.type.color(context);
        final int? daysLeft = debt.endDate?.toLocal().dayDifference(
          DateTime.now(),
        );

        final labelStyle = Theme.of(context).textTheme.labelSmall!.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: DecoratedBox(
            decoration: cardSurfaceDecoration(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    spacing: 16,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconDisplayer(
                        supportedIcon: SupportedIconService.instance
                            .getIconByID(debt.iconId),
                        mainColor: color,
                        size: 46,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              t.debts.details.collected_amount,
                              style: labelStyle,
                            ),
                            // Smaller when there is no space, and never cut
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 4,
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  CurrencyDisplayer(
                                    amountToConvert: collectedAmount,
                                    currency: debt.currency,
                                    integerStyle: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                      color: color,
                                    ),
                                  ),
                                  Text(
                                    '/',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  CurrencyDisplayer(
                                    amountToConvert: totalAmount,
                                    currency: debt.currency,
                                    integerStyle: Theme.of(
                                      context,
                                    ).textTheme.titleMedium!,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            AnimatedProgressBar(
                              value: progress.clamp(0.0, 1.0),
                              showPercentageText: true,
                              radius: 99,
                              width: 16,
                            ),
                            if (BreakPoint.of(
                              context,
                            ).isLargerThan(BreakpointID.sm))
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: _DebtDirectionBadge(debt: debt),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (MediaQuery.of(context).size.height > 500) ...[
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: Theme.of(
                      context,
                    ).colorScheme.outlineVariant.withValues(alpha: 0.35),
                  ),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _DebtInfoItem(
                            icon: Icons.calendar_today_rounded,
                            label: t.general.time.start_date,
                            child: Text(
                              DateFormat.yMMMd().format(debt.startDate),
                            ),
                          ),
                        ),
                        const VerticalDivider(
                          width: 0,
                          thickness: 0.5,
                          indent: 10,
                          endIndent: 10,
                        ),
                        Expanded(
                          child: _DebtInfoItem(
                            icon: debt.endDate != null
                                ? Icons.event_available_rounded
                                : Icons.event_busy_rounded,
                            label: t.general.time.end_date,
                            child: debt.endDate != null
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        DateFormat.yMMMd().format(
                                          debt.endDate!,
                                        ),
                                      ),
                                      if (daysLeft != null)
                                        Text(
                                          daysLeft > 0
                                              ? t.debts.details.in_days(
                                                  n: daysLeft,
                                                )
                                              : daysLeft == 0
                                              ? t.debts.details.due_today
                                              : t.debts.details.days_ago(
                                                  n: daysLeft.abs(),
                                                ),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall!
                                              .copyWith(
                                                color: daysLeft > 0
                                                    ? null
                                                    : AppColors.of(
                                                        context,
                                                      ).dangerText,
                                              ),
                                        ),
                                    ],
                                  )
                                : Text(
                                    t.debts.details.no_deadline,
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.45),
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                          ),
                        ),
                        const VerticalDivider(
                          width: 0,
                          thickness: 0.5,
                          indent: 10,
                          endIndent: 10,
                        ),
                        Expanded(
                          child: _DebtInfoItem(
                            icon: Icons.account_balance_wallet_outlined,
                            label: t.debts.details.remaining,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: CurrencyDisplayer(
                                    amountToConvert: remainingAmount,
                                    currency: debt.currency,
                                    integerStyle: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: remainingAmount > 0
                                          ? AppColors.of(context).dangerText
                                          : Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                    ),
                                  ),
                                ),
                                if (daysLeft != null &&
                                    daysLeft > 0 &&
                                    remainingAmount > 0)
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: BlurBasedOnPrivateMode(
                                      child: Text(
                                        "${UINumberFormatter.currency(currency: debt.currency, amountToConvert: remainingAmount / daysLeft).getFormattedAmount()} ${t.debts.details.per_day}",
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelSmall,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DebtInfoItem extends StatelessWidget {
  const _DebtInfoItem({
    required this.icon,
    required this.label,
    required this.child,
  });

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          Row(
            spacing: 4,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, size: 11, color: color),
              ),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          DefaultTextStyle(
            style: Theme.of(context).textTheme.labelLarge!,
            child: child,
          ),
        ],
      ),
    );
  }
}

class _DebtDirectionBadge extends StatelessWidget {
  const _DebtDirectionBadge({required this.debt});

  final Debt debt;

  @override
  Widget build(BuildContext context) {
    final color = debt.type.color(context);
    final label = debt.type.title(context);

    return Chip(
      avatar: Icon(debt.type.icon(), size: 14, color: color),
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide(color: color.withValues(alpha: 0.35)),
      labelStyle: Theme.of(context).textTheme.labelMedium!.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
