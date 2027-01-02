import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/transactions/widgets/accept_payment_dialog.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/utils/list_tile_action_item.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// What to know about the corrections of the balance before accepting it at
/// [date].
Future<String?> _correctionNotice(
  Translations t,
  MoneyTransaction transaction,
  DateTime date,
) async {
  final corrections = await BalanceCorrectionService.instance.watch().first;
  final accounts = [transaction.account, ?transaction.receivingAccount];
  final included = [
    for (final account in accounts)
      if (isInCorrectedBalance(corrections, account.id, date)) account.name,
  ];
  if (included.isNotEmpty) {
    return t.account.balance_correction.included(accounts: included.join(', '));
  }
  // It can have been paid before the correction
  return accounts.any(
        (a) => isInCorrectedBalance(corrections, a.id, transaction.date),
      )
      ? t.account.balance_correction.accept_today
      : null;
}

void showSkipTransactionModal(
  BuildContext context,
  MoneyTransaction transaction,
) {
  final t = Translations.of(context);
  final nextPaymentDate = transaction.followingDateToNext;

  confirmDialog(
    context,
    dialogTitle: t.transaction.next_payments.skip_dialog_title,
    confirmationText: t.ui_actions.confirm,
    contentParagraphs: [
      Text(
        nextPaymentDate != null
            ? t.transaction.next_payments.skip_dialog_msg(
                date: DateFormat.yMMMd().format(nextPaymentDate),
              )
            : t.recurrent_transactions.details.last_payment_info,
      ),
    ],
  ).then((isConfirmed) {
    if (isConfirmed != true) return;

    if (nextPaymentDate == null) {
      TransactionService.instance.deleteTransaction(transaction.id).then((
        value,
      ) {
        NitidoSnackbar.success(
          SnackbarParams(
            '${t.transaction.next_payments.skip_success}. ${t.transaction.next_payments.recurrent_rule_finished}',
          ),
        );

        RouteUtils.popRoute();
      });

      return;
    }

    // Change the next payment date and the remaining iterations (if required)
    TransactionService.instance.setTransactionNextPayment(transaction).then((
      inserted,
    ) {
      if (inserted == 0) return;

      NitidoSnackbar.success(
        SnackbarParams(t.transaction.next_payments.skip_success),
      );
    });
  });
}

List<ListTileActionItem> getPayActions(
  BuildContext context,
  MoneyTransaction transaction,
) {
  final t = Translations.of(context);

  payTransaction(DateTime datetime) async {
    final notice = await _correctionNotice(t, transaction, datetime);
    if (!context.mounted) return;

    final isRecurrent = transaction.recurrentInfo.isRecurrent;
    double? value;

    if (isRecurrent && transaction.isIncomeOrExpense) {
      final rates = await ExchangeRateService.instance.watchRates().first;
      final fixedCurrency = transaction.fixedCurrency == null
          ? null
          : await CurrencyService.instance
                .getCurrencyByCode(transaction.fixedCurrency!)
                .first;
      if (!context.mounted) return;

      final answer = await showDialog<PaymentAnswer>(
        context: context,
        builder: (_) => AcceptPaymentDialog(
          transaction: transaction,
          date: datetime,
          expected:
              transaction.fixedValueAt(rates, date: datetime) ??
              transaction.value,
          fixedCurrency: fixedCurrency,
          notice: notice,
        ),
      );
      if (answer == null) return;
      if (answer.skip) {
        if (context.mounted) showSkipTransactionModal(context, transaction);
        return;
      }

      value = answer.value;
    } else {
      final payConfirmed = await confirmDialog(
        context,
        dialogTitle: t.transaction.next_payments.accept_dialog_title,
        contentParagraphs: [
          Text(
            isRecurrent
                ? t.transaction.next_payments.accept_dialog_msg(
                    date: DateFormat.yMMMd().format(datetime),
                  )
                : t.transaction.next_payments.accept_dialog_msg_single,
          ),
          if (notice != null) ...[const SizedBox(height: 12), Text(notice)],
        ],
        showCancelButton: notice != null,
      );
      if (payConfirmed != true) return;
    }

    final isLastPayment = isRecurrent && transaction.isOnLastPayment;

    try {
      if (isRecurrent) {
        await TransactionService.instance.acceptNextPayment(
          transaction,
          date: datetime,
          value: value,
        );
      } else {
        await TransactionService.instance.acceptPendingTransaction(
          transaction,
          date: datetime,
        );
      }
    } catch (error) {
      NitidoSnackbar.error(SnackbarParams.fromError(error));
      return;
    }

    NitidoSnackbar.success(
      SnackbarParams(
        !isRecurrent
            ? t.transaction.edit_success
            : !isLastPayment
            ? t.transaction.new_success
            : '${t.transaction.new_success}. '
                  '${t.transaction.next_payments.recurrent_rule_finished}',
      ),
    );

    // The rule does not exist anymore
    if (isLastPayment) RouteUtils.popRoute();
  }

  return [
    ListTileActionItem(
      label: t.transaction.next_payments.accept_in_required_date(
        date: DateFormat.yMd().format(transaction.date),
      ),
      icon: Icons.today_rounded,
      onClick: transaction.date.compareTo(DateTime.now()) < 0
          ? () => payTransaction(transaction.date)
          : null,
    ),
    ListTileActionItem(
      label: t.transaction.next_payments.accept_today,
      icon: Icons.event_available_rounded,
      onClick: () => payTransaction(DateTime.now()),
    ),
  ];
}
