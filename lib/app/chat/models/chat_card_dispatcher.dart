import 'dart:convert';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/chat/models/chat_card_payload.dart';
import 'package:nitido/app/chat/theme/nitido_ai_tokens.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/models/currency/currency.dart';

// Maps read-only data-tool results to inline ChatCardPayloads.
// Only read-only tools become cards; mutating tools (create_transaction,
// create_transfer) keep going through showToolApprovalSheet. Unknown tools
// or malformed payloads fall back to the plain text bubble.
class ChatCardDispatcher {
  const ChatCardDispatcher();

  Future<ChatCardPayload?> fromToolResult({
    required String toolName,
    required Map<String, dynamic> args,
    required String rawJson,
  }) async {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return null;
      if (decoded['status'] != 'ok') return null;
      final data = decoded['data'];
      if (data is! Map<String, dynamic>) return null;

      switch (toolName) {
        case 'get_balance':
          return _balanceFromData(data);
        case 'get_stats_by_category':
          return _expenseFromData(data);
        default:
          return null;
      }
    } catch (e, st) {
      debugPrint('ChatCardDispatcher error for $toolName: $e\n$st');
      return null;
    }
  }

  /// Only the answers about all the accounts have a total, and a card.
  Future<BalancePayload?> _balanceFromData(Map<String, dynamic> data) async {
    final total = _asDouble(data['total']);
    final totalCurrency = await _currencyOf(data['totalCurrency']);
    final accounts = data['accounts'];
    if (total == null || totalCurrency == null || accounts is! List) {
      return null;
    }

    final byCurrency = <String, ({double native, double? converted})>{};
    for (final entry in accounts) {
      if (entry is! Map) continue;
      final code = entry['currency'] as String;
      final sum = byCurrency[code] ?? (native: 0, converted: 0);
      final converted = _asDouble(entry['convertedBalance']);
      byCurrency[code] = (
        native: sum.native + (_asDouble(entry['balance']) ?? 0),
        converted: converted == null ? null : (sum.converted ?? 0) + converted,
      );
    }

    final sorted = byCurrency.entries.sortedBy<num>(
      (e) => -(e.value.converted?.abs() ?? 0),
    );

    final rows = <BalanceBreakdownRow>[];
    for (final MapEntry(key: code, value: sum) in sorted) {
      final currency = await _currencyOf(code);
      if (currency == null) continue;
      final converted = sum.converted;
      rows.add(
        BalanceBreakdownRow(
          currency: currency,
          amount: sum.native,
          percent: converted == null
              ? null
              : total == 0
              ? 0
              : converted.abs() / total.abs(),
        ),
      );
    }

    // The total alone is enough when all the accounts have its currency
    final isOnlyTotal = rows.every(
      (row) => row.currency.code == totalCurrency.code,
    );

    return BalancePayload(
      kickerLabel: 'Saldo total',
      total: total,
      currency: totalCurrency,
      breakdown: isOnlyTotal ? null : rows,
    );
  }

  Future<ExpensePayload?> _expenseFromData(Map<String, dynamic> data) async {
    final total = _asDouble(data['total']);
    if (total == null || total == 0) return null;

    final currency = await _currencyOf(data['currency']);
    final categories = data['categories'];
    if (currency == null || categories is! List) return null;

    // More was given back than spent in the negative ones. They are not a part
    // of the total.
    final sumOfPositives = categories
        .map((entry) => max(0.0, _asDouble((entry as Map)['amount']) ?? 0))
        .sum;

    final rows = <ExpenseCategoryRow>[];
    for (final entry in categories) {
      if (entry is! Map) continue;
      final id = entry['categoryId']?.toString();
      final name = (entry['categoryName'] as String?) ?? '—';
      final amount = _asDouble(entry['amount']) ?? 0.0;
      Color dotColor = NitidoAiTokens.hexBank;
      if (id != null) {
        try {
          final cat = await CategoryService.instance.getCategoryById(id).first;
          if (cat != null) {
            dotColor = ColorHex.get(cat.color);
          }
        } catch (_) {
          // Category lookup is best-effort; fallback color is acceptable.
        }
      }
      rows.add(
        ExpenseCategoryRow(
          label: name,
          dotColor: dotColor,
          amount: amount,
          percent: amount <= 0 ? 0.0 : amount / sumOfPositives,
        ),
      );
    }

    if (rows.isEmpty) return null;

    return ExpensePayload(
      kickerLabel: data['type'] == 'income' ? 'Ingresos' : 'Gastos',
      total: total,
      currency: currency,
      categories: rows,
    );
  }

  Future<Currency?> _currencyOf(Object? code) async => code is String
      ? await CurrencyService.instance.getCurrencyByCode(code).first
      : null;

  static double? _asDouble(Object? raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw);
    return null;
  }

  // Not wired to a current tool — the agent lacks a dedicated
  // "pick_account" tool, so AccountPickCard is surfaced only via a
  // future dedicated tool. Kept as a helper so later tandas can use it
  // by reading the user's existing accounts directly from AccountService.
  Future<AccountPickPayload> accountPickFromService({String? prompt}) async {
    final accounts = await AccountService.instance.getAccounts().first;
    final items = <AccountPickItem>[];
    for (final a in accounts) {
      final bal = await AccountService.instance
          .getAccountMoney(account: a, convertToPreferredCurrency: false)
          .first;
      final initial = a.name.isEmpty
          ? '?'
          : a.name.characters.first.toUpperCase();
      final color = a.color != null
          ? ColorHex.get(a.color!)
          : NitidoAiTokens.hexBank;
      items.add(
        AccountPickItem(
          id: a.id,
          name: a.name,
          initial: initial,
          tileColor: color,
          balance: bal,
          currencyCode: a.currency.code,
        ),
      );
    }
    return AccountPickPayload(accounts: items, prompt: prompt);
  }
}
