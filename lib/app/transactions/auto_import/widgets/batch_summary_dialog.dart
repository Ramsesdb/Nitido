import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/transactions/auto_import/widgets/pending_import_tile.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/services/auto_import/review/batch_review.dart';
import 'package:nitido/core/services/auto_import/review/captured_currency.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// What confirming several proposals would save, and what is left out, before
/// doing it. Pops true to save.
class BatchSummaryDialog extends StatelessWidget {
  const BatchSummaryDialog({
    super.key,
    required this.plan,
    this.title,
    this.intro,
    this.cancelLabel,
  });

  final BatchPlan plan;

  /// Instead of the usual ones, to tell first where the proposals came from.
  final String? title;
  final Widget? intro;
  final String? cancelLabel;

  String _accounts(PlannedImport item) =>
      [item.account.name, ?item.destination?.name].join(' → ');

  /// What moves. Of a transfer, also what arrives, which is what can be checked
  /// against the bank.
  String _total(List<PlannedImport> items) {
    final sent = formatImportMoney(
      items.map((i) => i.amount).sum,
      items.first.account.currencyId,
    );
    final destination = items.first.destination;
    if (destination == null) return sent;

    final received = formatImportMoney(
      items.map((i) => i.valueInDestiny!).sum,
      destination.currencyId,
    );
    return '$sent → $received';
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final texts = t.pending_imports;
    final ready = plan.ready;
    final left = plan.skipped.values.sum;

    final categories = groupBy(
      ready.map((item) => item.categoryName).nonNulls,
      (name) => name,
    );

    // Totals by type and account, to see where each thing goes
    final totals = groupBy(
      ready,
      (item) => (item.type, item.account.id, item.destination?.id),
    );

    String typeName(TransactionType type, int n) => switch (type) {
      TransactionType.income => t.transaction.types.income(n: n),
      TransactionType.expense => t.transaction.types.expense(n: n),
      TransactionType.transfer => t.transaction.types.transfer(n: n),
    };

    String reasonName(SkipReason reason) => switch (reason) {
      SkipReason.alreadyReviewed => texts.reasons.already_reviewed,
      SkipReason.possibleDuplicate => texts.reasons.possible_duplicate,
      SkipReason.p2p => texts.reasons.p2p,
      SkipReason.noAmount => texts.reasons.no_amount,
      SkipReason.lowConfidence => texts.reasons.low_confidence,
      SkipReason.noAccount => texts.reasons.no_account,
      SkipReason.noCategory => texts.reasons.no_category,
      SkipReason.noRate => texts.reasons.no_rate,
      SkipReason.noDestination => texts.reasons.no_destination,
      SkipReason.otherCurrency => texts.reasons.other_currency,
      SkipReason.beforeOpening => texts.reasons.before_opening,
    };

    return AlertDialog(
      title: Text(title ?? texts.batch_title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (intro case final intro?) ...[
              intro,
              if (ready.isNotEmpty || left > 0) const SizedBox(height: 16),
            ],
            if (ready.isEmpty && left > 0)
              Text(texts.batch_nothing)
            else if (ready.isNotEmpty) ...[
              Text(texts.batch_ready(n: ready.length)),
              const SizedBox(height: 8),
              for (final items in totals.values)
                BlurBasedOnPrivateMode(
                  child: Text(
                    '${typeName(items.first.type, items.length)} '
                    '(${items.length}) · ${_accounts(items.first)}: '
                    '${_total(items)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              if (categories.isNotEmpty)
                Text(
                  texts.batch_categories(
                    list: [
                      for (final MapEntry(key: name, value: items)
                          in categories.entries)
                        '$name (${items.length})',
                    ].join(', '),
                  ),
                ),
              for (final item in ready.where((i) => i.isConverted))
                BlurBasedOnPrivateMode(
                  fontSize: Theme.of(context).textTheme.bodySmall!.fontSize,
                  child: Text(
                    texts.converted(
                      original: formatImportMoney(
                        item.pending.amount,
                        capturedCurrency(item.pending.currencyId),
                      ),
                      converted: formatImportMoney(
                        item.amount,
                        item.account.currencyId,
                      ),
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              if (plan.included > 0)
                Text(
                  t.account.balance_correction.batch_included(n: plan.included),
                ),
            ],
            if (left > 0) ...[
              const SizedBox(height: 16),
              Text(texts.batch_left(n: left)),
              for (final MapEntry(key: reason, value: count)
                  in plan.skipped.entries)
                Text('• ${reasonName(reason)}: $count'),
            ],
          ],
        ),
      ),
      actions: ready.isEmpty
          ? [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(t.ui_actions.close),
              ),
            ]
          : [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(cancelLabel ?? t.ui_actions.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(texts.save_n(n: ready.length)),
              ),
            ],
    );
  }
}
