import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/common/widgets/attachment_viewer.dart';
import 'package:nitido/app/currencies/widgets/rate_source_badge.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/transactions/label_value_info_table.dart';
import 'package:nitido/app/transactions/utils/transaction_details.utils.dart';
import 'package:nitido/app/transactions/widgets/translucent_transaction_status_card.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/extensions/padding.extension.dart';
import 'package:nitido/core/extensions/string.extension.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate.dart';
import 'package:nitido/core/models/supported-icon/supported_icon.dart';
import 'package:nitido/core/services/supported_icon/supported_icon_service.dart';
import 'package:nitido/core/models/tags/tag.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/nitido_quick_actions_buttons.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/database/services/debts/debt_service.dart';
import 'package:nitido/core/models/debt/debt.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/view-actions/transaction_view_actions_service.dart';
import 'package:nitido/core/utils/constants.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../core/models/transaction/transaction_type.enum.dart';
import '../../core/presentation/app_colors.dart';

class TransactionDetailAction {
  final String label;
  final IconData icon;

  final void Function() onClick;

  TransactionDetailAction({
    required this.label,
    required this.icon,
    required this.onClick,
  });
}

class TransactionDetailsPage extends StatefulWidget {
  const TransactionDetailsPage({
    super.key,
    required this.transaction,
    required this.heroTag,
  });

  final MoneyTransaction transaction;

  final Object? heroTag;

  @override
  State<TransactionDetailsPage> createState() => _TransactionDetailsPageState();
}

class _TransactionDetailsPageState extends State<TransactionDetailsPage> {
  /// The rate that was applied to the transaction: from the account to the one
  /// that receives the money in transfers, and to the currency that was
  /// preferred then in the rest (the current one if it is not known).
  ///
  /// Returns `null` if the transaction does not need any.
  ({String from, String to})? _getAppliedRateCurrencies(
    MoneyTransaction transaction,
  ) {
    final from = transaction.account.currencyId;
    final to = transaction.isTransfer
        ? transaction.receivingAccount?.currencyId
        : transaction.exchangeRateCurrency ??
              appStateSettings[SettingKey.preferredCurrency];

    return to == null || to == from ? null : (from: from, to: to);
  }

  /// The transaction in the preferred currency, with one of the rates of the
  /// currency of its account.
  Widget _buildConvertedAmountTile(
    MoneyTransaction transaction, {
    required String title,
    required CurrencyInDB preferredCurrency,
    required Stream<double?> rate,
  }) {
    return StreamBuilder(
      stream: rate,
      builder: (context, snapshot) {
        final rate = snapshot.data;

        return buildInfoListTile(
          title: title,
          subtitle: Row(
            children: [
              const Icon(Icons.currency_exchange_rounded, size: 12),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  rate == null
                      ? Translations.of(
                          context,
                        ).currencies.exchange_rate_not_available
                      : formatRate(
                          rate,
                          from: transaction.account.currencyId,
                          to: preferredCurrency.code,
                        ),
                ),
              ),
            ],
          ),
          trailing: rate == null
              ? const Text('--')
              : CurrencyDisplayer(
                  currency: preferredCurrency,
                  integerStyle: const TextStyle(fontWeight: FontWeight.bold),
                  amountToConvert: rate * transaction.value,
                ),
        );
      },
    );
  }

  Widget _cardPay({
    required MoneyTransaction transaction,
    required DateTime date,
    bool isNext = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
      child: ListTile(
        enabled: isNext,
        contentPadding: const EdgeInsets.only(left: 16, right: 6),
        tileColor: transaction.nextPayStatus!
            .color(context)
            .withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(
          isNext ? transaction.nextPayStatus!.icon : Icons.access_time,
          color: transaction.nextPayStatus!.color(context),
        ),
        title: Text(DateFormat.yMMMd().format(date)),
        subtitle: !isNext
            ? null
            : Text(
                transaction.nextPayStatus!.displayDaysToPay(
                  context,
                  transaction.daysToPay(),
                ),
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            IconButton(
              color: AppColors.of(context).danger,
              disabledColor: AppColors.of(
                context,
              ).danger.withValues(alpha: 0.7),
              icon: const Icon(Icons.cancel_rounded),
              tooltip: t.transaction.next_payments.skip,
              onPressed: !isNext
                  ? null
                  : () => showSkipTransactionModal(context, transaction),
            ),
            IconButton(
              onPressed: !isNext
                  ? null
                  : () => showPayModal(context, transaction),
              color: AppColors.of(context).success,
              tooltip: !isNext ? null : t.transaction.next_payments.accept,
              disabledColor: AppColors.of(
                context,
              ).success.withValues(alpha: 0.7),
              icon: const Icon(Icons.price_check_rounded),
            ),
          ],
        ),
      ),
    );
  }

  void showPayModal(BuildContext context, MoneyTransaction transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...(getPayActions(context, transaction).map(
                (e) => ListTile(
                  leading: Icon(e.icon),
                  title: Text(e.label),
                  enabled: e.onClick != null,
                  onTap: e.onClick == null
                      ? null
                      : () {
                          RouteUtils.popRoute();
                          e.onClick!();
                        },
                ),
              )),
              if (transaction.recurrentInfo.isRecurrent &&
                  transaction.isOnLastPayment)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        weight: 200,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          t.recurrent_transactions.details.last_payment_info,
                          style: Theme.of(context).textTheme.labelSmall!
                              .copyWith(fontWeight: FontWeight.w300),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget statusDisplayer(MoneyTransaction transaction) {
    if (transaction.status == null && transaction.recurrentInfo.isNoRecurrent) {
      throw Exception('Error');
    }

    if (transaction.recurrentInfo.isRecurrent) {
      return _recurrencyStatusCard(transaction);
    }

    return _transactionStatusCard(transaction);
  }

  Widget _recurrencyStatusCard(MoneyTransaction transaction) {
    final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final color = isDarkTheme
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.primary.lighten(0.2);

    return TranslucentTransactionStatusCard(
      color: color,
      initiallyExpanded: true,
      icon: Icons.repeat_rounded,
      title: t.recurrent_transactions.details.title,
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(t.recurrent_transactions.details.descr),
            ),
            Column(
              children: [
                ...transaction
                    .getNextDatesOfRecurrency(limit: 3)
                    .mapIndexed(
                      (index, e) => _cardPay(
                        date: e,
                        transaction: transaction,
                        isNext: index == 0,
                      ),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _transactionStatusCard(MoneyTransaction transaction) {
    final color = transaction.status!.color;

    return TranslucentTransactionStatusCard(
      color: color,
      initiallyExpanded: transaction.status == TransactionStatus.pending,
      icon: transaction.status?.icon,
      title: t.transaction.status
          .tr_status(status: transaction.status!.displayName(context))
          .capitalize(),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(transaction.status!.description(context)),
            if (transaction.status == TransactionStatus.pending)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: color.darken(0.2),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => showPayModal(context, transaction),
                  child: Text(t.transaction.next_payments.accept_dialog_title),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder(
      stream: TransactionService.instance.getTransactionById(
        widget.transaction.id,
      ),
      initialData: widget.transaction,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const LinearProgressIndicator();
        }

        final transaction = snapshot.data!;

        final transactionDetailsActions = TransactionViewActionService()
            .transactionDetailsActions(
              context,
              transaction: transaction,
              navigateBackOnDelete: true,
            );

        return PageFramework(
          title: t.transaction.details,
          // As the header below it, also when the page is scrolled
          appBarBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBarScrolledUnderElevation: 0,
          body: CustomScrollView(
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _TransactionDetailHeader(
                  heroTag: widget.heroTag,
                  transaction: transaction,
                  textScale: MediaQuery.textScalerOf(context).scale(14) / 14,
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        24,
                      ).withSafeBottom(context),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (transaction.status != null ||
                              transaction.recurrentInfo.isRecurrent)
                            statusDisplayer(transaction),
                          if (transaction.isReversed)
                            TranslucentTransactionStatusCard(
                              color: AppColors.of(context).brand,
                              body: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  transaction.type == TransactionType.expense
                                      ? t
                                            .transaction
                                            .reversed
                                            .description_for_expenses
                                      : t
                                            .transaction
                                            .reversed
                                            .description_for_incomes,
                                ),
                              ),
                              icon: MoneyTransaction.reversedIcon,
                              title: t.transaction.reversed.title,
                            ),
                          CardWithHeader(
                            title: 'Info',
                            body: LabelValueInfoTable(
                              items: [
                                // The header cuts a long one, with big texts
                                if (transaction.title case final title?)
                                  LabelValueInfoItem(
                                    label: t.transaction.form.title_short,
                                    value: Text(title),
                                  ),
                                LabelValueInfoItem(
                                  value: buildInfoTileWithIconAndColor(
                                    icon: transaction.account.icon,
                                    color: transaction.account
                                        .getComputedColor(context)
                                        .lighten(
                                          isAppInDarkBrightness(context)
                                              ? 0.5
                                              : 0,
                                        ),
                                    data: transaction.account.name,
                                  ),
                                  label: transaction.isTransfer
                                      ? t.transfer.form.from
                                      : t.general.account,
                                ),
                                if (transaction.isIncomeOrExpense)
                                  LabelValueInfoItem(
                                    value: buildInfoTileWithIconAndColor(
                                      icon:
                                          transaction.category?.icon ??
                                          SupportedIconService
                                              .instance
                                              .defaultSupportedIcon,
                                      color:
                                          ColorHex.get(
                                            transaction.category?.color ??
                                                '737373',
                                          ).lighten(
                                            isAppInDarkBrightness(context)
                                                ? 0.5
                                                : 0,
                                          ),
                                      data: transaction.category?.name ?? '',
                                    ),
                                    label: t.general.category,
                                  ),
                                if (transaction.isTransfer)
                                  LabelValueInfoItem(
                                    value: buildInfoTileWithIconAndColor(
                                      icon: transaction.receivingAccount!.icon,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      data: transaction.receivingAccount!.name,
                                    ),
                                    label: t.transfer.form.to,
                                  ),
                                // --- Received amount in destination currency ---
                                if (transaction.isTransfer &&
                                    transaction.valueInDestiny != null &&
                                    transaction.receivingAccount != null &&
                                    transaction
                                            .receivingAccount!
                                            .currency
                                            .code !=
                                        transaction.account.currency.code)
                                  LabelValueInfoItem(
                                    value: CurrencyDisplayer(
                                      amountToConvert:
                                          transaction.valueInDestiny!,
                                      currency: transaction
                                          .receivingAccount!
                                          .currency,
                                      integerStyle: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    label: t.transfer.form.received_amount,
                                  ),
                                LabelValueInfoItem(
                                  value: Text(
                                    DateFormat.yMMMMd().format(
                                      transaction.date,
                                    ),
                                  ),
                                  label: t.general.time.date,
                                ),
                                LabelValueInfoItem(
                                  value: Text(
                                    DateFormat.Hm().format(transaction.date),
                                  ),
                                  label: t.general.time.time,
                                ),
                                if (transaction.fixedValue case final value?)
                                  LabelValueInfoItem(
                                    label: t.transaction.fixed_amount.agreed,
                                    value: StreamBuilder(
                                      stream: CurrencyService.instance
                                          .getCurrencyByCode(
                                            transaction.fixedCurrency!,
                                          ),
                                      builder: (context, snapshot) => Row(
                                        mainAxisSize: MainAxisSize.min,
                                        spacing: 6,
                                        children: [
                                          if (snapshot.data
                                              case final currency?)
                                            Flexible(
                                              child: CurrencyDisplayer(
                                                amountToConvert: value.abs(),
                                                currency: currency,
                                              ),
                                            ),
                                          if (transaction.fixedRateSource
                                              case final source?)
                                            RateSourceBadge(rawSource: source),
                                        ],
                                      ),
                                    ),
                                  )
                                else if (_getAppliedRateCurrencies(transaction)
                                    case final currencies?)
                                  LabelValueInfoItem(
                                    label: t.transaction.form.rate_applied,
                                    // Without knowing the currency of the
                                    // saved one, showing it could be wrong
                                    value:
                                        transaction.exchangeRateApplied !=
                                                null &&
                                            (transaction.isTransfer ||
                                                transaction
                                                        .exchangeRateCurrency !=
                                                    null)
                                        ? Row(
                                            mainAxisSize: MainAxisSize.min,
                                            spacing: 6,
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  formatRate(
                                                    transaction
                                                        .exchangeRateApplied!,
                                                    from: currencies.from,
                                                    to: currencies.to,
                                                  ),
                                                ),
                                              ),
                                              if (transaction
                                                      .exchangeRateSource !=
                                                  null)
                                                RateSourceBadge(
                                                  rawSource: transaction
                                                      .exchangeRateSource,
                                                ),
                                            ],
                                          )
                                        : Text(
                                            t.general.unspecified,
                                            style: const TextStyle(
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                  ),
                              ],
                            ),
                          ),
                          if (transaction.tags.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            CardWithHeader(
                              title: t.tags.display(n: 2),
                              bodyPadding: const EdgeInsets.all(12),
                              body: Wrap(
                                spacing: 6,
                                runSpacing: 0,
                                children: List.generate(
                                  transaction.tags.length,
                                  (index) {
                                    final tag = transaction.tags[index];

                                    return TransactionTagChip(tag: tag);
                                  },
                                ),
                              ),
                            ),
                          ],
                          if (transaction.debtId != null)
                            _LinkedDebtCard(
                              debtId: transaction.debtId!,
                              transactionId: transaction.id,
                            ),
                          const SizedBox(height: 12),
                          FutureBuilder(
                            future: AttachmentsService.instance.firstByOwner(
                              ownerType: AttachmentOwnerType.transaction,
                              ownerId: transaction.id,
                              role: 'receipt',
                            ),
                            builder: (context, snapshot) {
                              final attachment = snapshot.data;
                              if (attachment == null) {
                                return const SizedBox.shrink();
                              }

                              return SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.receipt_long_outlined),
                                  label: Text(t.transaction.view_receipt),
                                  onPressed: () async {
                                    final file = await AttachmentsService
                                        .instance
                                        .resolveFile(attachment);
                                    if (!file.existsSync() ||
                                        !context.mounted) {
                                      return;
                                    }

                                    await RouteUtils.pushRoute(
                                      AttachmentViewer(
                                        file: file,
                                        attachmentId: attachment.id,
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                          if (transaction.notes != null) ...[
                            const SizedBox(height: 16),
                            CardWithHeader(
                              title: t.transaction.form.description,
                              bodyPadding: const EdgeInsets.all(16),
                              body: Text(transaction.notes!),
                            ),
                          ],
                          StreamBuilder(
                            stream: CurrencyService.instance
                                .ensureAndGetPreferredCurrency(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData ||
                                  snapshot.data!.code ==
                                      transaction.account.currencyId) {
                                return Container();
                              }

                              final userCurrency = snapshot.data!;

                              return Container(
                                margin: const EdgeInsets.only(top: 16),
                                child: CardWithHeader(
                                  title: t.transaction.form
                                      .exchange_to_preferred_title(
                                        currency: userCurrency.code,
                                      ),
                                  body: Column(
                                    children: [
                                      _buildConvertedAmountTile(
                                        transaction,
                                        title: t.general.today,
                                        preferredCurrency: userCurrency,
                                        rate: ExchangeRateService.instance
                                            .calculateExchangeRateToPreferredCurrency(
                                              fromCurrency: transaction
                                                  .account
                                                  .currencyId,
                                            ),
                                      ),
                                      _buildConvertedAmountTile(
                                        transaction,
                                        title: t
                                            .transaction
                                            .form
                                            .exchange_to_preferred_in_date,
                                        preferredCurrency: userCurrency,
                                        rate:
                                            !transaction.isTransfer &&
                                                transaction
                                                        .exchangeRateCurrency ==
                                                    userCurrency.code &&
                                                transaction
                                                        .exchangeRateApplied !=
                                                    null
                                            ? Stream.value(
                                                transaction.exchangeRateApplied,
                                              )
                                            : ExchangeRateService.instance
                                                  .calculateExchangeRate(
                                                    fromCurrency: transaction
                                                        .account
                                                        .currencyId,
                                                    toCurrency:
                                                        userCurrency.code,
                                                    date: transaction.date,
                                                    oldestRateIfMissing: true,
                                                  ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          CardWithHeader(
                            title: t.general.quick_actions,
                            body: NitidoQuickActionsButton(
                              actions: transactionDetailsActions,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  ListTile buildInfoListTile({
    required String title,
    required Widget trailing,
    Widget? subtitle,
  }) {
    return ListTile(
      minVerticalPadding: 4,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
      trailing: trailing,
      subtitle: subtitle,
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.85),
        ),
      ),
    );
  }

  Row buildInfoTileWithIconAndColor({
    required SupportedIcon icon,
    required String data,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon.display(color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(data, style: TextStyle(color: color)),
        ),
      ],
    );
  }
}

/// The colors of the chip of a tag: a tint of its color, with the name readable
/// on it in light and dark mode.
({Color background, Color foreground}) tagChipColors(
  BuildContext context,
  Tag tag,
) {
  final isDark = isAppInDarkBrightness(context);

  return (
    background: tag.colorData.withValues(alpha: isDark ? 0.24 : 0.14),
    foreground: isDark ? tag.colorData.lighten(0.5) : tag.colorData.darken(0.2),
  );
}

class TransactionTagChip extends StatelessWidget {
  const TransactionTagChip({
    super.key,
    required this.tag,
    this.visualDensity = VisualDensity.standard,
  });

  final Tag tag;
  final VisualDensity visualDensity;

  @override
  Widget build(BuildContext context) {
    final colors = tagChipColors(context, tag);

    if (visualDensity == VisualDensity.compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          spacing: 2,
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Tag.icon, color: colors.foreground, size: 14),
            Flexible(
              child: Text(
                tag.name,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium!.copyWith(color: colors.foreground),
              ),
            ),
          ],
        ),
      );
    }

    return Chip(
      backgroundColor: colors.background,
      shape: const StadiumBorder(side: BorderSide.none),
      elevation: 0,
      label: Text(
        tag.name,
        style: Theme.of(
          context,
        ).textTheme.labelMedium!.copyWith(color: colors.foreground),
      ),
      visualDensity: visualDensity,
      avatar: Icon(Tag.icon, color: colors.foreground),
    );
  }
}

class _TransactionDetailHeader extends SliverPersistentHeaderDelegate {
  const _TransactionDetailHeader({
    required this.transaction,
    required this.heroTag,
    required this.textScale,
  });

  final MoneyTransaction transaction;
  final Object? heroTag;

  /// The heights grow with the texts, so that they are not cut.
  final double textScale;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlap) {
    final shrinkPercent = shrinkOffset / maxExtent;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final detailStyle = textTheme.bodySmall!.copyWith(
      fontSize: 13,
      color: colors.onSurfaceVariant,
    );

    final amount = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 100),
        style: textTheme.headlineMedium!.copyWith(
          fontSize: 34 - (1 - pow(1 - shrinkPercent, 4)) * 16,
          fontWeight: FontWeight.bold,
          color: transaction.status == TransactionStatus.voided
              ? Colors.grey.shade400
              : transaction.type == TransactionType.transfer
              ? null
              : transaction.type.color(context),
          decoration: transaction.status == TransactionStatus.voided
              ? TextDecoration.lineThrough
              : null,
        ),
        child: CurrencyDisplayer(
          amountToConvert: transaction.value,
          currency: transaction.account.currency,
        ),
      ),
    );

    // It has to fill the height that the header has
    return SizedBox.expand(
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(
            // Only when there is something scrolled under it
            bottom: BorderSide(
              color: colors.outlineVariant.withValues(
                alpha: shrinkOffset > 0 ? 0.4 : 0,
              ),
            ),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 16,
          children: [
            Expanded(
              child: LayoutBuilder(
                // Smaller when there is no space, and never cut
                builder: (context, constraints) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.bottomStart,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        amount,
                        Text(
                          transaction.displayName(context),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium!.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (transaction.recurrentInfo.isNoRecurrent)
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder:
                                (Widget child, Animation<double> animation) {
                                  return SizeTransition(
                                    sizeFactor: animation,
                                    child: ScaleTransition(
                                      scale: animation,
                                      alignment: Alignment.centerLeft,
                                      child: child,
                                    ),
                                  );
                                },
                            child: shrinkPercent > 0.3
                                ? const SizedBox.shrink()
                                : Text(
                                    transaction.date.year == currentYear
                                        ? DateFormat.MMMMEEEEd().format(
                                            transaction.date,
                                          )
                                        : DateFormat.yMMMEd().format(
                                            transaction.date,
                                          ),
                                    style: detailStyle,
                                  ),
                          )
                        else
                          Row(
                            children: [
                              Icon(
                                Icons.repeat_rounded,
                                size: 14,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  transaction.recurrentInfo.formText(context),
                                  style: detailStyle.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Hero(
              tag: heroTag ?? UniqueKey(),
              child: transaction.getDisplayIcon(
                context,
                size: 42 - (1 - pow(1 - shrinkPercent, 4)) * 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  double get maxExtent => 120 * textScale;

  @override
  double get minExtent => 80 * textScale;

  @override
  bool shouldRebuild(covariant _TransactionDetailHeader oldDelegate) =>
      oldDelegate.transaction != transaction ||
      oldDelegate.heroTag != heroTag ||
      oldDelegate.textScale != textScale;
}

class _LinkedDebtCard extends StatelessWidget {
  const _LinkedDebtCard({required this.debtId, required this.transactionId});

  final String debtId;
  final String transactionId;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder<Debt?>(
      stream: DebtService.instance.getDebtById(debtId),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return const SizedBox.shrink();
        }

        final debt = snapshot.data!;
        final color = debt.type.color(context);

        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: CardWithHeader(
            title: t.debts.display(n: 1),
            body: ListTile(
              leading: Icon(Debt.icon, color: color),
              title: Text(debt.name),
              trailing: IconButton(
                icon: const Icon(Icons.link_off_rounded),
                tooltip: t.debts.actions.unlink_transaction.title,
                onPressed: () {
                  TransactionViewActionService()
                      .unlinkTransactionFromDebtWithAlertAndSnackbar(
                        context,
                        transactionId: transactionId,
                      );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
