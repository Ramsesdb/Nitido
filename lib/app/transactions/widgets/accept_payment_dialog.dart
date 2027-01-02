import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/utils/text_field_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// What the user does with the next payment: skip it, or accept it with the
/// amount that it really had.
typedef PaymentAnswer = ({bool skip, double value});

/// Asks how much was paid or received in the next payment of a recurrent
/// income or expense.
class AcceptPaymentDialog extends StatefulWidget {
  const AcceptPaymentDialog({
    super.key,
    required this.transaction,
    required this.date,
    required this.expected,
    this.fixedCurrency,
    this.notice,
  });

  final MoneyTransaction transaction;
  final DateTime date;

  /// The amount with the rate of [date], with the sign of the transaction.
  final double expected;

  /// The currency of the agreed amount, if it is not the one of the account.
  final CurrencyInDB? fixedCurrency;

  /// Something to know before accepting it.
  final String? notice;

  @override
  State<AcceptPaymentDialog> createState() => _AcceptPaymentDialogState();
}

class _AcceptPaymentDialogState extends State<AcceptPaymentDialog> {
  late final CurrencyInDB _currency = widget.transaction.account.currency;
  late final _controller = TextEditingController(
    text: formatDecimalsForField(
      widget.expected.abs(),
      _currency.decimalPlaces,
    ),
  );

  /// Null while what is typed is not a valid amount
  double? get _amount {
    final amount = parseEditedAmount(
      _controller.text,
      widget.expected.abs(),
      decimalPlaces: _currency.decimalPlaces,
    );

    return amount == null || amount <= 0 ? null : amount;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close({required bool skip}) {
    final amount = _amount ?? 0;

    Navigator.of(context).pop<PaymentAnswer>((
      skip: skip,
      value: widget.expected < 0 ? -amount : amount,
    ));
  }

  Widget _row(String label, Widget value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    spacing: 12,
    children: [
      Flexible(child: Text(label)),
      Flexible(child: value),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final texts = t.transaction.fixed_amount;
    final transaction = widget.transaction;
    final amount = _amount;

    return AlertDialog(
      title: Text(t.transaction.next_payments.accept_dialog_title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              '${transaction.displayName(context)}, '
              '${DateFormat.yMMMd().format(widget.date)}',
            ),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: transaction.type == TransactionType.expense
                    ? texts.paid
                    : texts.received,
                suffixText: _currency.symbol,
                errorText: amount == null
                    ? t.general.validations.invalid_number
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            if ((widget.fixedCurrency, transaction.fixedValue) case (
              final currency?,
              final fixedValue?,
            )) ...[
              _row(
                texts.agreed,
                CurrencyDisplayer(
                  amountToConvert: fixedValue.abs(),
                  currency: currency,
                ),
              ),
              _row(
                texts.resulting_rate,
                Text(
                  amount == null || fixedValue == 0
                      ? '--'
                      : formatRate(
                          amount / fixedValue.abs(),
                          from: currency.code,
                          to: _currency.code,
                        ),
                  textAlign: TextAlign.end,
                ),
              ),
              Text(
                texts.hint,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (widget.notice case final notice?) Text(notice),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => _close(skip: true),
          child: Text(t.transaction.next_payments.skip),
        ),
        TextButton(
          onPressed: amount == null ? null : () => _close(skip: false),
          child: Text(t.transaction.next_payments.accept),
        ),
      ],
    );
  }
}
