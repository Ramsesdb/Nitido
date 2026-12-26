import 'package:flutter/material.dart' show DateUtils;
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';

/// The accounts that the AI may know about, and the ids of those that it must
/// not mention because Hidden Mode is locked.
///
/// Nothing about a hidden account can reach the AI provider: ask for the
/// visible ones, and leave out the transactions of the others with
/// `TransactionFilterSet.excludeAccountsIDs`, which also covers the transfers
/// between a visible account and a hidden one.
Future<({List<Account> visible, List<String> hiddenIds})> readAccountsForAi([
  AccountService? accountService,
]) async {
  final accounts = await (accountService ?? AccountService.instance)
      .getAccounts()
      .first;

  bool isHidden(Account account) =>
      HiddenModeService.instance.isLocked && account.type == AccountType.saving;

  return (
    visible: accounts.where((account) => !isHidden(account)).toList(),
    hiddenIds: accounts.where(isHidden).map((account) => account.id).toList(),
  );
}

/// Reads a date written by the model, or returns `null` if it is not a date.
///
/// The models add a `Z` to local dates. If it was taken into account, the
/// transactions of the first day of the month would go to the previous one.
DateTime? parseAiDate(Object? raw) => raw is String
    ? DateTime.tryParse(
        raw.trim().replaceFirst(RegExp(r'[zZ]$'), ''),
      )?.toLocal()
    : null;

/// Reads the end of a period written by the model. The day counts when there is
/// no time: 'from the 1st until today' has the expenses of today.
DateTime? parseAiPeriodEnd(Object? raw) {
  final date = parseAiDate(raw);

  return date != null &&
          RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch((raw as String).trim())
      ? DateTime(date.year, date.month, date.day + 1)
      : date;
}

/// The moment of a transaction made on [date], which may be only a day, or
/// `null` if some of its [accounts] did not exist yet.
///
/// The models do not know the time and make it up, so one of today that has not
/// come yet is [now]. Otherwise the transaction would be pending.
DateTime? resolveTransactionDate(
  DateTime date,
  Iterable<Account> accounts, {
  required DateTime now,
}) {
  if (DateUtils.isSameDay(date, now) &&
      (date.isAfter(now) || date == DateUtils.dateOnly(now))) {
    return now;
  }

  for (final Account(date: opening) in accounts) {
    if (date.isBefore(DateTime(opening.year, opening.month, opening.day))) {
      return null;
    }
    if (date.isBefore(opening)) date = opening;
  }

  return date;
}
