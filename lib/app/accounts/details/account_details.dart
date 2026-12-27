import 'dart:math';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/accounts/account_form.dart';
import 'package:nitido/app/accounts/details/account_details_actions.dart';
import 'package:nitido/app/accounts/statement_import/widgets/undo_banner.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/settings/widgets/pin_modal.dart';
import 'package:nitido/app/transactions/label_value_info_list.dart';
import 'package:nitido/app/transactions/transactions.page.dart';
import 'package:nitido/app/transactions/widgets/transaction_list.dart';
import 'package:nitido/app/transactions/widgets/transaction_list_tile.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/extensions/padding.extension.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/bottom_sheet_footer.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/presentation/widgets/form_fields/date_form_field.dart';
import 'package:nitido/core/presentation/widgets/inline_info_card.dart';
import 'package:nitido/core/presentation/widgets/modal_container.dart';
import 'package:nitido/core/presentation/widgets/nitido_quick_actions_buttons.dart';
import 'package:nitido/core/presentation/widgets/no_results.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/visible_filters_builder.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AccountDetailsPage extends StatefulWidget {
  const AccountDetailsPage({
    super.key,
    required this.account,
    required this.accountIconHeroTag,
  });

  final Account account;

  final Object? accountIconHeroTag;

  @override
  State<AccountDetailsPage> createState() => _AccountDetailsPageState();
}

class _AccountDetailsPageState extends State<AccountDetailsPage> {
  late final Stream<BalanceCorrectionInDB?> _correction =
      BalanceCorrectionService.instance.watchLatest(widget.account.id);

  LabelValueInfoListItem buildCopyableTile(String title, String value) {
    return LabelValueInfoListItem(
      label: title,
      value: Text(value),
      trailing: IconButton(
        onPressed: () {
          Clipboard.setData(ClipboardData(text: value))
              .then((_) {
                NitidoSnackbar.success(
                  SnackbarParams(t.general.clipboard.success(x: title)),
                );
              })
              .catchError((_) {
                NitidoSnackbar.error(SnackbarParams(t.general.clipboard.error));
              });
        },
        icon: const Icon(Icons.copy_rounded),
      ),
    );
  }

  /// The last correction of the balance, that can be removed.
  LabelValueInfoListItem _buildCorrection(
    Account account,
    BalanceCorrectionInDB correction,
  ) => LabelValueInfoListItem(
    label: t.account.balance_correction.last,
    value: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CurrencyDisplayer(
          amountToConvert: correction.balance,
          currency: account.currency,
        ),
        Text(DateFormat.yMMMd().add_Hm().format(correction.date.toLocal())),
      ],
    ),
    trailing: IconButton(
      icon: const Icon(Icons.delete_outline_rounded),
      tooltip: t.account.balance_correction.remove,
      onPressed: () async {
        final isConfirmed = await confirmDialog(
          context,
          dialogTitle: t.account.balance_correction.remove,
          contentParagraphs: [Text(t.account.balance_correction.remove_descr)],
          confirmationText: t.ui_actions.confirm,
          showCancelButton: true,
        );
        if (isConfirmed == true) {
          await BalanceCorrectionService.instance.delete(correction.id);
        }
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return PageFramework(
      title: t.account.details,
      // As the header below it, also when the page is scrolled
      appBarBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBarScrolledUnderElevation: 0,
      body: StreamBuilder(
        stream: HiddenModeService.instance.isLockedStream.switchMap(
          (_) => AccountService.instance.getAccountById(widget.account.id),
        ),
        initialData: widget.account,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const LinearProgressIndicator();
          }

          final account = snapshot.data!;

          // The app can be locked with this page open
          if (HiddenModeService.instance.isHidden(account)) {
            return NoResults(
              description: t.settings.hidden_mode.hidden_account,
              showIllustration: false,
              bottom: FilledButton.icon(
                icon: const Icon(Icons.lock_open_rounded),
                label: Text(t.settings.hidden_mode.pin.unlock_title),
                onPressed: () => showUnlockPinModal(context),
              ),
            );
          }

          final accountDetailsActions =
              AccountDetailsActions.getAccountDetailsActions(
                context,
                account: account,
                navigateBackOnDelete: true,
              );

          return CustomScrollView(
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _AccountDetailHeader(
                  account: account,
                  accountIconHeroTag: widget.accountIconHeroTag,
                  textScale: MediaQuery.textScalerOf(context).scale(14) / 14,
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    24,
                  ).withSafeBottom(context),
                  child: Column(
                    children: [
                      StreamBuilder(
                        stream: _correction,
                        builder: (context, correction) => CardWithHeader(
                          title: 'Info',
                          footer: CardFooterWithSingleButton(
                            text: t.ui_actions.edit,
                            icon: Icon(Icons.edit_rounded),
                            onButtonClick: () => RouteUtils.pushRoute(
                              AccountFormPage(account: account),
                            ),
                          ),
                          body: LabelValueInfoList(
                            items: [
                              if (correction.data case final data?)
                                _buildCorrection(account, data),
                              // The header cuts a long one, with big texts
                              LabelValueInfoListItem(
                                label: t.account.form.name,
                                value: Text(account.name),
                              ),
                              LabelValueInfoListItem(
                                value: Text(
                                  DateFormat.yMMMMEEEEd().add_Hm().format(
                                    account.date,
                                  ),
                                ),
                                label: t.account.date,
                              ),
                              if (account.isClosed) ...[
                                LabelValueInfoListItem(
                                  label: t.account.close_date,
                                  value: Text(
                                    DateFormat.yMMMMEEEEd().add_Hm().format(
                                      account.closingDate!,
                                    ),
                                  ),
                                ),
                              ],
                              LabelValueInfoListItem(
                                label: t.account.types.title,
                                value: Text(account.type.title(context)),
                              ),
                              if (account.iban != null) ...[
                                buildCopyableTile(
                                  t.account.form.iban,
                                  account.iban!,
                                ),
                              ],
                              if (account.swift != null) ...[
                                buildCopyableTile(
                                  t.account.form.swift,
                                  account.swift!,
                                ),
                              ],
                              if (account.description != null) ...[
                                LabelValueInfoListItem(
                                  label: t.account.form.notes,
                                  value: Text(account.description!),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      StatementImportUndoBanner(accountId: account.id),
                      VisibleFiltersBuilder(
                        filters: TransactionFilterSet(
                          status: TransactionStatus.notIn({
                            TransactionStatus.pending,
                            TransactionStatus.voided,
                          }),
                          accountsIDs: [widget.account.id],
                        ),
                        builder: (context, filters) => CardWithHeader(
                          title: t.home.last_transactions,
                          bodyPadding: const EdgeInsets.symmetric(vertical: 6),
                          footer: StreamBuilder(
                            stream: TransactionService.instance
                                .countTransactions(filters: filters),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData || snapshot.data! < 5) {
                                return const SizedBox.shrink();
                              }

                              return CardFooterWithSingleButton(
                                onButtonClick: () {
                                  RouteUtils.pushRoute(
                                    TransactionsPage(
                                      filters: TransactionFilterSet(
                                        accountsIDs: [widget.account.id],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          body: TransactionListComponent(
                            tileBuilder: (transaction) => TransactionListTile(
                              transaction: transaction,
                              showAccount: false,
                              heroTag:
                                  'account-details-page__tr-icon-${transaction.id}',
                            ),
                            filters: filters,
                            limit: 5,
                            showGroupDivider: false,
                            onEmptyList: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                t.transaction.list.empty,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      CardWithHeader(
                        title: t.general.quick_actions,
                        body: NitidoQuickActionsButton(
                          actions: accountDetailsActions,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AccountDetailHeader extends SliverPersistentHeaderDelegate {
  const _AccountDetailHeader({
    required this.account,
    required this.accountIconHeroTag,
    required this.textScale,
  });

  final Account account;
  final Object? accountIconHeroTag;

  /// The heights grow with the texts, so that they are not cut.
  final double textScale;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlap) {
    final shrinkPercent = shrinkOffset / maxExtent;
    final theme = Theme.of(context);

    // It has to fill the height that the header has
    return SizedBox.expand(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          border: Border(
            bottom: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: shrinkPercent > 0.5
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.end,
          spacing: 16,
          children: [
            Expanded(
              child: LayoutBuilder(
                // Smaller when there is no space, and never cut
                builder: (context, constraints) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: _buildBalance(context, shrinkPercent),
                  ),
                ),
              ),
            ),
            Hero(
              tag: accountIconHeroTag ?? UniqueKey(),
              child: account.displayIcon(
                context,
                size: 48 - (1 - pow(1 - shrinkPercent, 4)) * 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalance(BuildContext context, double shrinkPercent) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          account.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall!.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        StreamBuilder(
          stream: AccountService.instance.getAccountMoney(account: account),
          builder: (context, snapshot) {
            // Nothing is known until the movements are read, not even a zero
            if (!snapshot.hasData) {
              return const Skeletonizer(child: Bone(width: 160, height: 40));
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 100),
                    style: theme.textTheme.headlineMedium!.copyWith(
                      fontSize: 34 - (1 - pow(1 - shrinkPercent, 4)) * 17,
                      fontWeight: FontWeight.w700,
                    ),
                    child: CurrencyDisplayer(
                      amountToConvert: snapshot.data!,
                      currency: account.currency,
                    ),
                  ),
                ),
                StreamBuilder<double?>(
                  stream: ExchangeRateService.instance
                      .calculateExchangeRateToPreferredCurrency(
                        amount: snapshot.data!,
                        fromCurrency: account.currency.code,
                      ),
                  builder: (context, currencySnapshot) {
                    if (currencySnapshot.connectionState ==
                            ConnectionState.waiting ||
                        currencySnapshot.data == null ||
                        currencySnapshot.data == snapshot.data ||
                        snapshot.data! == 0) {
                      return Container();
                    }

                    return Row(
                      spacing: 4,
                      children: [
                        Icon(
                          Icons.currency_exchange_rounded,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        CurrencyDisplayer(
                          amountToConvert: currencySnapshot.data!,
                        ),
                      ],
                    );
                  },
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  @override
  double get maxExtent => 120 * textScale;

  @override
  double get minExtent => 80 * textScale;

  @override
  bool shouldRebuild(covariant _AccountDetailHeader oldDelegate) =>
      oldDelegate.account != account || oldDelegate.textScale != textScale;
}

class ArchiveWarnDialog extends StatefulWidget {
  const ArchiveWarnDialog({
    super.key,
    required this.currentBalance,
    required this.account,
  });

  final double currentBalance;
  final Account account;

  @override
  State<ArchiveWarnDialog> createState() => _ArchiveWarnDialogState();
}

class _ArchiveWarnDialogState extends State<ArchiveWarnDialog> {
  DateTime date = DateTime.now();

  late final Stream<BalanceCorrectionInDB?> _correction =
      BalanceCorrectionService.instance.watchLatest(widget.account.id);

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _correction,
    builder: (context, correction) => StreamBuilder(
      stream: TransactionService.instance.countTransactions(
        filters: TransactionFilterSet(
          accountsIDs: [widget.account.id],
          minDate: date,
        ),
      ),
      builder: (context, snapshot) {
        final hasNoTransactions = !snapshot.hasData || snapshot.data! == 0;
        final isBeforeCorrection = correction.data?.date.isAfter(date) ?? false;

        return ModalContainer(
          title: t.account.close.title,
          footer: BottomSheetFooter(
            submitText: t.ui_actions.continue_text,
            submitIcon: Icons.check,
            onSaved:
                !hasNoTransactions ||
                    widget.currentBalance != 0 ||
                    isBeforeCorrection
                ? null
                : () {
                    AccountService.instance
                        .updateAccount(
                          widget.account.copyWith(
                            closingDate: drift.Value(date),
                          ),
                        )
                        .then((value) {
                          RouteUtils.popRoute(true);

                          NitidoSnackbar.success(
                            SnackbarParams(t.account.close.success),
                          );
                        })
                        .catchError((err) {
                          RouteUtils.popRoute();

                          NitidoSnackbar.error(SnackbarParams.fromError(err));
                        });
                  },
          ),
          bodyPadding: const EdgeInsets.symmetric(horizontal: 16),
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(t.account.close.warn),
              const SizedBox(height: 22),
              DateTimeFormField(
                decoration: InputDecoration(
                  suffixIcon: const Icon(Icons.event),
                  labelText: '${t.account.close_date} *',
                ),
                initialDate: date,
                firstDate: widget.account.date,
                lastDate: DateTime.now(),
                dateFormat: DateFormat.yMMMd().add_jm(),
                validator: (e) =>
                    e == null ? t.general.validations.required : null,
                onDateSelected: (DateTime value) {
                  setState(() {
                    date = value;
                  });
                },
              ),
              if (!hasNoTransactions ||
                  widget.currentBalance != 0 ||
                  isBeforeCorrection) ...[
                const SizedBox(height: 12),
                InlineInfoCard(
                  mode: InlineInfoCardMode.warn,
                  text: widget.currentBalance != 0
                      ? t.account.close.should_have_zero_balance
                      : isBeforeCorrection
                      ? t.account.balance_correction.closing_before
                      : t.account.close.should_have_no_transactions,
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    ),
  );
}
