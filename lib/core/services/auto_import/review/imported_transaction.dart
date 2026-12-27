import 'dart:convert';

import 'package:flutter/material.dart' show DateUtils, StringCharacters;
import 'package:intl/intl.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/binance/binance_balance.dart';
import 'package:nitido/core/utils/uuid.dart';

/// An amount as the forms of the auto-import write it.
String formatImportAmount(double amount) =>
    NumberFormat('0.00######', 'en_US').format(amount);

/// What Binance sent, or nothing for the rest of the channels.
Map<String, dynamic> binanceItemOf(PendingImportInDB pending) {
  if (pending.channel != CaptureChannel.api.dbValue) return const {};
  try {
    final item = jsonDecode(pending.rawText);
    return item is Map<String, dynamic> ? item : const {};
  } on FormatException {
    return const {};
  }
}

/// The row that the AI wrote, while its text is kept.
Map<String, dynamic> _aiRowOf(PendingImportInDB pending) {
  if (pending.channel != CaptureChannel.ai.dbValue) return const {};
  try {
    final row = jsonDecode(pending.rawText);
    return row is Map<String, dynamic> ? row : const {};
  } on FormatException {
    // The old texts are forgotten
    return const {};
  }
}

/// The note that an AI wrote for the movement. Without the text of what tells
/// apart the movements, which the dedupe reads in the notes.
String? aiNoteOf(PendingImportInDB pending) {
  final note = _aiRowOf(pending)['nota'];
  if (note is! String || note.trim().isEmpty) return null;
  return note
      .trim()
      .characters
      .take(500)
      .toString()
      .replaceAll('[auto:', '[auto ')
      .replaceAll('ref=', 'ref ');
}

/// Whether the AI wrote something in a field, readable or not.
bool isAiValueWritten(Object? value) =>
    value != null && (value is! String || value.trim().isNotEmpty);

/// Whether the AI wrote what arrives of a transfer and it could not be used:
/// nothing else is filled in instead.
bool isAiReceivedUnclear(PendingImportInDB pending) =>
    pending.type == TransactionType.transfer.databaseValue &&
    pending.valueInDestiny == null &&
    isAiValueWritten(_aiRowOf(pending)['importe_destino']);

/// The bank or app of the [sender] of a captured movement.
String bankTag(String? sender) {
  if (sender == null) return 'unknown';
  if (sender.contains('bdv') || sender == '2661' || sender == '2662') {
    return 'bdv';
  }
  if (sender.contains('binance')) return 'binance';
  if (sender.contains('zinli')) return 'zinli';
  return sender;
}

/// Where the movement came from, its reference and its commission. The dedupe
/// looks for the reference here.
String importNotes(PendingImportInDB pending) {
  // What follows the @ is only to tell apart movements with the same reference
  final ref = pending.bankRef?.split('@').first ?? '-';
  final item = binanceItemOf(pending);
  final fee =
      double.tryParse('${item['transactionFee'] ?? item['commission']}') ?? 0;
  final coin = item['coin'] ?? item['asset'];
  final note = aiNoteOf(pending);

  return '[auto:${pending.channel}:${bankTag(pending.sender)}] ref=$ref'
      '${fee > 0 ? ' comision=${formatImportAmount(fee)} $coin' : ''}'
      '${note == null ? '' : ' | $note'}';
}

/// A new transaction saved from a captured movement. [amount] is positive, in
/// the currency of the account.
TransactionInDB importedTransaction({
  required TransactionType type,
  required String accountId,
  required double amount,
  required DateTime date,
  String? title,
  String? notes,
  String? categoryId,
  String? receivingAccountId,
  double? valueInDestiny,
}) {
  final now = DateTime.now();
  return TransactionInDB(
    id: generateUUID(),
    date: date,
    accountID: accountId,
    value: type == TransactionType.expense ? -amount : amount,
    title: title == null || title.isEmpty ? null : title,
    notes: notes == null || notes.isEmpty ? null : notes,
    type: type,
    categoryID: categoryId,
    receivingAccountID: receivingAccountId,
    valueInDestiny: valueInDestiny,
    isHidden: false,
    // Without a status it would be out of the stats, budgets and goals
    status: date.isAfter(now)
        ? TransactionStatus.pending
        : TransactionStatus.reconciled,
    createdAt: now,
  );
}

/// Runs [change], which saves or removes something of the movement of
/// [pending] in [accountIds]. The balances that Binance had already counted do
/// not change.
Future<void> keepingBinanceBalance(
  PendingImportInDB pending,
  Set<String> accountIds,
  Future<void> Function() change,
) => pending.channel == CaptureChannel.api.dbValue
    ? BinanceBalance(
        AppDB.instance,
      ).addMovement(accountIds: accountIds, date: pending.date, save: change)
    : change();

/// The first of [accounts] that did not exist yet at [date], when the movement
/// of [pending] would be saved in it: its initial balance already has that
/// money. Not where Binance keeps the balance and had counted it.
Future<AccountInDB?> accountOpenedAfter(
  PendingImportInDB pending,
  DateTime date,
  Iterable<AccountInDB> accounts,
) async {
  final moment = date.toLocal();
  // An AI only has the day right, and a date at midnight has no time
  final isDayOnly =
      pending.channel == CaptureChannel.ai.dbValue ||
      moment == DateUtils.dateOnly(moment);
  final balance = BinanceBalance(AppDB.instance);

  for (final account in accounts) {
    final opening = account.date.toLocal();
    if (moment.isBefore(isDayOnly ? DateUtils.dateOnly(opening) : opening) &&
        (pending.channel != CaptureChannel.api.dbValue ||
            !await balance.hasCounted(account.id, pending.date))) {
      return account;
    }
  }
  return null;
}

/// Saves [transaction] as what [pending] was confirmed into.
///
/// Returns false, without changes, if the proposal was not waiting for the user
/// anymore (e.g. it was confirmed on another screen).
Future<bool> saveImported(
  PendingImportInDB pending,
  TransactionInDB transaction,
) => AppDB.instance.transaction(() async {
  final service = PendingImportService.instance;
  if (!await service.review(pending.id, TransactionProposalStatus.confirmed)) {
    return false;
  }

  await keepingBinanceBalance(pending, {
    transaction.accountID,
    ?transaction.receivingAccountID,
  }, () => TransactionService.instance.insertTransaction(transaction));
  await service.updatePendingImportStatus(
    pending.id,
    TransactionProposalStatus.confirmed,
    createdTransactionId: transaction.id,
  );
  return true;
});
