import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/transactions/form/transaction_form.page.dart';
import 'package:nitido/app/transactions/transaction_details.page.dart';
import 'package:nitido/core/database/services/user-setting/enum/transaction-swipe-actions.enum.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/models/date-utils/periodicity.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/animations/animated_expanded.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/fit_words.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/ui_number_formatter.dart';
import 'package:nitido/core/presentation/widgets/title_and_amount.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/view-actions/transaction_view_actions_service.dart';
import 'package:nitido/core/utils/constants.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../../core/presentation/app_colors.dart';

class TransactionListTile extends StatelessWidget {
  const TransactionListTile({
    super.key,
    required this.transaction,
    this.showDateTime = true,
    this.showAccount = true,
    this.periodicityInfo,
    required this.heroTag,
    this.onLongPress,
    this.onTap,
    this.isSelected = false,
    this.applySwipeActions = false,
    this.preventDefaultOnTap = false,
  });

  final MoneyTransaction transaction;

  final Periodicity? periodicityInfo;

  /// Whether to show the date and time in the subtitle. Defaults to `true`
  final bool showDateTime;

  /// Whether to show the account name in the subtitle. Defaults to `true`
  final bool showAccount;

  final Object? heroTag;

  /// Whether to apply the swipe actions defined in the user settings. If `false`,
  /// the tile will not be dismissible and won't show the swipe action background.
  /// Defaults to `false`
  final bool applySwipeActions;

  /// Action to trigger when the tile is long pressed. If `null`,
  /// the tile will display a modal with some quick actions for
  /// this transaction
  final void Function()? onLongPress;

  /// Action to trigger when the tile is pressed. If `null`,
  /// the tile will redirect to the `transaction-details-page`
  final void Function()? onTap;

  /// If `true`, prevents the default onTap action. Only have an effect if the
  /// onTap parameter is not null. Defaults to `false`
  final bool preventDefaultOnTap;

  final bool isSelected;

  bool get showPeriodicityInfo =>
      periodicityInfo != null && transaction.recurrentInfo.isRecurrent;

  void showTransactionActions(
    BuildContext context,
    MoneyTransaction transaction,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: TransactionViewActionService()
              .transactionDetailsActions(context, transaction: transaction)
              .map(
                (e) => ListTile(
                  leading: Icon(e.icon),
                  title: Text(e.label),
                  onTap: e.onClick == null
                      ? null
                      : () {
                          RouteUtils.popRoute();
                          e.onClick!();
                        },
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget showSwipeActionBg(BuildContext context, SettingKey settingKey) {
    final isLeft = settingKey == SettingKey.transactionSwipeLeftAction;
    final isRight = settingKey == SettingKey.transactionSwipeRightAction;

    if (!isLeft && !isRight) {
      throw Exception('Invalid SettingKey for swipe action background');
    }

    final swipeAction = TransactionSwipeAction.fromString(
      appStateSettings[settingKey],
    );

    if (swipeAction == null) {
      return Container();
    }

    final shouldRemoveStatus =
        swipeAction != TransactionSwipeAction.delete &&
        swipeAction != TransactionSwipeAction.edit &&
        transaction.status == swipeAction.toTransactionStatus();

    final bgColor = shouldRemoveStatus
        ? nullTransactionStatus.color
        : swipeAction.color(context);
    final contrastColor = swipeAction.contrastColor(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(color: bgColor),
      child: Column(
        crossAxisAlignment: isRight
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 2,
        children: [
          Icon(
            shouldRemoveStatus ? nullTransactionStatus.icon : swipeAction.icon,
            color: contrastColor,
            size: 28,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showTime =
        appStateSettings[SettingKey.transactionTileShowTime] == '1';

    final tileContent = ListTile(
      // A big amount goes below the name instead of breaking it
      title: TitleAndAmount(
        titleShare: 0.5,
        title: Row(
          // The marks go next to the first line of a long name
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: FitWords(
                minScale: 0.6,
                child: Text(
                  transaction.displayName(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textWidthBasis: TextWidthBasis.longestLine,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (transaction.status case final status?
                when periodicityInfo == null)
              _nameMark(
                Icon(status.icon, color: status.color.darken(0.1), size: 12),
              ),
            if (transaction.recurrentInfo.isRecurrent)
              _nameMark(
                Icon(
                  Icons.repeat,
                  color: Theme.of(context).colorScheme.primary,
                  size: 12,
                ),
              ),
            if (transaction.isReversed)
              _nameMark(
                Icon(
                  MoneyTransaction.reversedIcon,
                  size: 12,
                  color: AppColors.of(context).brand,
                ),
              ),
            if (transaction.account.isTrackingHistorical(transaction.date))
              _nameMark(
                Tooltip(
                  message: t.account.badge.pre_tracking_tooltip,
                  child: Icon(
                    Icons.history,
                    size: 12,
                    color: Theme.of(context).disabledColor,
                  ),
                ),
              ),
          ],
        ),
        amount: CurrencyDisplayer(
          amountToConvert: periodicityInfo != null
              ? transaction.getUnifiedMoneyForAPeriod(
                  periodicity: periodicityInfo!,
                )
              : transaction.value,
          currency: transaction.account.currency,
          integerStyle: TextStyle(
            color: transaction.status == TransactionStatus.voided
                ? Colors.grey.shade400
                : transaction.isIncomeOrExpense
                ? transaction.type.color(context)
                : null,
            decoration: transaction.status == TransactionStatus.voided
                ? TextDecoration.lineThrough
                : null,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      isThreeLine: true,
      // Without it, the ones of two lines can take the 88 of the three lines
      minTileHeight: 64,
      // The same on both sides, as the totals of the days and the cards
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      subtitle: DefaultTextStyle(
        style: Theme.of(context).textTheme.labelMedium!.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  Row(
                    spacing: 4,
                    children: [
                      if (showAccount) ...[
                        IconDisplayer(
                          supportedIcon: transaction.account.icon,
                          size: 14,
                          mainColor: transaction.account
                              .getComputedColor(context)
                              .lightenPastel(
                                amount: isAppInDarkBrightness(context)
                                    ? 0.12
                                    : 0,
                              ),
                          secondaryColor: Colors.transparent,
                          padding: 0,
                        ),
                        // Cut a long name, so that the date fits
                        Flexible(
                          child: Text(
                            transaction.account.name,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],

                      if (showDateTime && !showPeriodicityInfo) ...[
                        if (showAccount) const Text('•'),
                        Builder(
                          builder: (context) {
                            DateFormat dateFormat = DateFormat.yMMMd();

                            if (currentYear == transaction.date.year) {
                              dateFormat = DateFormat.MMMd();
                            }

                            if (showTime) {
                              dateFormat = dateFormat.add_Hm();
                            }

                            return Text(dateFormat.format(transaction.date));
                          },
                        ),
                      ],
                    ],
                  ),
                  if (transaction.notes != null &&
                      transaction.notes!.isNotEmpty)
                    Text(
                      transaction.notes!,
                      style: TextStyle(fontStyle: FontStyle.italic),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                  if (transaction.tags.isNotEmpty &&
                      appStateSettings[SettingKey.transactionTileShowTags] ==
                          '1') ...[
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: transaction.tags
                          .map(
                            (tag) => TransactionTagChip(
                              tag: tag,
                              visualDensity: VisualDensity.compact,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),

            // ----------------- RIGHT SIDE -----------------
            if (!showDateTime && !showPeriodicityInfo && showTime)
              Text(DateFormat.Hm().format(transaction.date)),
            if (showPeriodicityInfo)
              // With big texts it gets smaller, to leave room for the account
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.5,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.topEnd,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      AnimatedExpanded(
                        expand: periodicityInfo! != transaction.intervalPeriod,
                        child: BlurBasedOnPrivateMode(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                ...UINumberFormatter.currency(
                                  amountToConvert: transaction.value,
                                  currency: transaction.account.currency,
                                ).getTextSpanList(context),
                                if (transaction.recurrentInfo.intervalEach! !=
                                    1)
                                  TextSpan(
                                    text:
                                        ' / ${transaction.recurrentInfo.intervalEach!.toStringAsFixed(0)}',
                                  ),
                                if (transaction.recurrentInfo.intervalEach! ==
                                    1)
                                  const TextSpan(text: ' / '),
                                TextSpan(
                                  text: transaction
                                      .recurrentInfo
                                      .intervalPeriod!
                                      .periodText(
                                        context,
                                        isPlural:
                                            transaction
                                                .recurrentInfo
                                                .intervalEach! >
                                            1,
                                      )
                                      .toLowerCase(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      buildNextPayStatusChip(context),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      leading: Hero(
        tag: heroTag ?? UniqueKey(),
        child: isSelected
            ? Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.circle, size: 28 + 12),
                  Icon(
                    Icons.check,
                    size: 24,
                    color: Theme.of(context).colorScheme.surface,
                  ),
                ],
              )
            : transaction.getDisplayIcon(context, size: 28, padding: 6),
      ),
      selected: isSelected,
      selectedTileColor: Theme.of(
        context,
      ).colorScheme.primary.withValues(alpha: 0.15),
      onTap:
          onTap ??
          (preventDefaultOnTap
              ? null
              : () {
                  RouteUtils.pushRoute(
                    TransactionDetailsPage(
                      transaction: transaction,
                      heroTag: heroTag,
                    ),
                  );
                }),
      onLongPress:
          onLongPress ?? () => showTransactionActions(context, transaction),
    );

    final leftAction = TransactionSwipeAction.fromString(
      appStateSettings[SettingKey.transactionSwipeLeftAction],
    );
    final rightAction = TransactionSwipeAction.fromString(
      appStateSettings[SettingKey.transactionSwipeRightAction],
    );

    if (!applySwipeActions || (leftAction == null && rightAction == null)) {
      return tileContent;
    }

    return Dismissible(
      key: Key(transaction.id),
      direction: _getDismissDirection(),
      dragStartBehavior: DragStartBehavior.down,
      background: showSwipeActionBg(
        context,
        SettingKey.transactionSwipeRightAction,
      ),
      secondaryBackground: showSwipeActionBg(
        context,
        SettingKey.transactionSwipeLeftAction,
      ),
      confirmDismiss: (direction) async {
        final action = direction == DismissDirection.startToEnd
            ? rightAction
            : direction == DismissDirection.endToStart
            ? leftAction
            : null;

        if (action == null) {
          return false;
        }

        unawaited(
          Future.delayed(const Duration(milliseconds: 200)).then((_) async {
            if (!context.mounted) return;
            await executeTransactionSwipeAction(context, transaction, action);
          }),
        );

        return false;
      },
      child: tileContent,
    );
  }

  /// A small icon after the name of the transaction.
  Widget _nameMark(Widget icon) =>
      Padding(padding: const EdgeInsets.only(left: 4, top: 4), child: icon);

  Widget buildNextPayStatusChip(BuildContext context) {
    final color = transaction.nextPayStatus!.color(context);
    // The amber of the ones coming soon can not be read on a light background
    final textColor = isAppInDarkBrightness(context)
        ? color
        : color.darken(0.3);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 8),
      margin: const EdgeInsets.only(left: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(transaction.nextPayStatus!.icon, size: 14, color: textColor),
          Text(
            transaction.nextPayStatus!.displayDaysToPay(
              context,
              transaction.daysToPay(),
            ),
            style: Theme.of(context).textTheme.labelSmall!.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool> executeTransactionSwipeAction(
  BuildContext context,
  MoneyTransaction transaction,
  TransactionSwipeAction swipeAction,
) async {
  final t = Translations.of(context);
  ScaffoldMessenger.of(context).removeCurrentSnackBar();

  switch (swipeAction) {
    case TransactionSwipeAction.delete:
      TransactionViewActionService().deleteTransactionWithAlertAndSnackBar(
        context,
        transactionId: transaction.id,
        navigateBack: false,
      );
      break;
    case TransactionSwipeAction.edit:
      await RouteUtils.pushRoute(
        TransactionFormPage(transactionToEdit: transaction),
      );

      break;
    case TransactionSwipeAction.voided:
    case TransactionSwipeAction.pending:
    case TransactionSwipeAction.reconciled:
    case TransactionSwipeAction.unreconciled:
      final trStatus = transaction.status;
      final newTrStatus = trStatus == swipeAction.toTransactionStatus()
          ? null
          : swipeAction.toTransactionStatus();

      await TransactionViewActionService().updateTransactionStatus(
        transaction.id,
        newTrStatus,
      );

      NitidoSnackbar.success(SnackbarParams(t.transaction.edit_success));
      break;
  }

  return false;
}

DismissDirection _getDismissDirection() {
  final leftSwipeStatusCode = TransactionSwipeAction.fromString(
    appStateSettings[SettingKey.transactionSwipeLeftAction],
  );

  final rightSwipeStatusCode = TransactionSwipeAction.fromString(
    appStateSettings[SettingKey.transactionSwipeRightAction],
  );

  if (leftSwipeStatusCode == null && rightSwipeStatusCode == null) {
    return DismissDirection.none;
  } else if (leftSwipeStatusCode == null) {
    return DismissDirection.startToEnd;
  } else if (rightSwipeStatusCode == null) {
    return DismissDirection.endToStart;
  }
  return DismissDirection.horizontal;
}
