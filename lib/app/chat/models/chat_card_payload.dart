import 'package:flutter/material.dart';
import 'package:nitido/core/database/app_db.dart';

sealed class ChatCardPayload {
  const ChatCardPayload();
}

class AccountPickPayload extends ChatCardPayload {
  final List<AccountPickItem> accounts;
  final String? prompt;

  const AccountPickPayload({required this.accounts, this.prompt});
}

class AccountPickItem {
  final String id;
  final String name;
  final String initial;
  final Color tileColor;
  final double balance;
  final String currencyCode;

  const AccountPickItem({
    required this.id,
    required this.name,
    required this.initial,
    required this.tileColor,
    required this.balance,
    required this.currencyCode,
  });
}

class ExpensePayload extends ChatCardPayload {
  final String kickerLabel;
  final double total;
  final CurrencyInDB currency;
  final double? deltaPct;
  final List<ExpenseCategoryRow> categories;

  const ExpensePayload({
    required this.kickerLabel,
    required this.total,
    required this.currency,
    required this.categories,
    this.deltaPct,
  });
}

class ExpenseCategoryRow {
  final String label;
  final Color dotColor;
  final double amount;
  final double percent;

  const ExpenseCategoryRow({
    required this.label,
    required this.dotColor,
    required this.amount,
    required this.percent,
  });
}

class BalancePayload extends ChatCardPayload {
  final String kickerLabel;
  final double total;
  final CurrencyInDB currency;
  final List<BalanceBreakdownRow>? breakdown;

  const BalancePayload({
    required this.kickerLabel,
    required this.total,
    required this.currency,
    this.breakdown,
  });
}

class BalanceBreakdownRow {
  final CurrencyInDB currency;

  /// In [currency]
  final double amount;

  /// Part of the total, or `null` if it is not in the total because its rate is
  /// unknown.
  final double? percent;

  const BalanceBreakdownRow({
    required this.currency,
    required this.amount,
    required this.percent,
  });
}
