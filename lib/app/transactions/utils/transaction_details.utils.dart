import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/utils/list_tile_action_item.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

List<ListTileActionItem> getPayActions(
  BuildContext context,
  MoneyTransaction transaction,
) {
  final t = Translations.of(context);

  payTransaction(DateTime datetime) async {
    final payConfirmed = await confirmDialog(
      context,
      dialogTitle: t.transaction.next_payments.accept_dialog_title,
      contentParagraphs: [
        Text(
          transaction.recurrentInfo.isRecurrent
              ? t.transaction.next_payments.accept_dialog_msg(
                  date: DateFormat.yMMMd().format(datetime),
                )
              : t.transaction.next_payments.accept_dialog_msg_single,
        ),
      ],
    );

    if (payConfirmed != true) {
      return;
    }

    final isRecurrent = transaction.recurrentInfo.isRecurrent;
    final isLastPayment = isRecurrent && transaction.isOnLastPayment;

    try {
      if (isRecurrent) {
        await TransactionService.instance.acceptNextPayment(
          transaction,
          date: datetime,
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
