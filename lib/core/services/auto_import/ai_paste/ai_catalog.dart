import 'package:flutter/material.dart' show DateUtils, StringCharacters;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/ai/tools/ai_tool_data.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_block.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_choices.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_share.dart';
import 'package:nitido/core/services/auto_import/review/captured_currency.dart';
import 'package:nitido/core/services/auto_import/review/imported_transaction.dart';
import 'package:nitido/core/services/auto_import/review/learned_choices.dart';

/// The sender of the proposals that were pasted.
const kAiPasteSender = 'clipboard';

/// The sender of the ones that came from the mailbox of Claude.
const kAiMailboxSender = 'claude';

/// Why a row can not be added to the inbox.
enum AiRowError { type, amount, currency, date, futureDate, closedAccount }

sealed class AiRow {}

class AiValidRow extends AiRow {
  AiValidRow(this.proposal);

  final TransactionProposal proposal;
}

class AiRejectedRow extends AiRow {
  AiRejectedRow(
    this.error, {
    required this.ref,
    this.concept,
    this.amount,
    this.currency,
  });

  final AiRowError error;

  /// The reference that it was read with.
  final String ref;
  final String? concept;
  final double? amount;
  final String? currency;
}

/// What a block of an AI can name: the open accounts that can be shown now, the
/// categories and the currencies.
class AiCatalog {
  AiCatalog({
    required this.accounts,
    required this.closedAccounts,
    required this.categories,
    required this.currencies,
    this.choices = const AiChoices(),
    this.correctedAt = const {},
  });

  final List<Account> accounts;
  final List<Account> closedAccounts;
  final List<Category> categories;
  final Set<String> currencies;

  /// What the user chose to tell the AI.
  final AiChoices choices;

  /// The date of the last balance correction of each account.
  final Map<String, DateTime> correctedAt;

  static Future<AiCatalog> load() async {
    final visible = (await readAccountsForAi()).visible;
    final db = AppDB.instance;

    return AiCatalog(
      accounts: visible.where((a) => !a.isClosed).toList(),
      closedAccounts: visible.where((a) => a.isClosed).toList(),
      categories: await CategoryService.instance.getCategories().first,
      currencies: {
        for (final c in await db.select(db.currencies).get()) c.code,
      },
      choices: await AiChoices.load(),
      correctedAt: {
        // Sorted by date: the last one of each account stays
        for (final c in await BalanceCorrectionService.instance.watch().first)
          c.accountID: c.date,
      },
    );
  }

  static const _types = {
    'gasto': TransactionType.expense,
    'ingreso': TransactionType.income,
    'transferencia': TransactionType.transfer,
  };

  /// Reads a row of a block. An account or a category that is not clear is left
  /// empty: the user chooses it, and nothing is made up.
  AiRow read(
    Object? row, {
    required String ref,
    required DateTime now,
    String sender = kAiPasteSender,
  }) {
    if (row is! Map) return AiRejectedRow(AiRowError.type, ref: ref);

    final concept = _textOf(row['concepto'], maxLength: 200);
    final amount = _amountOf(row['importe']);
    final currency = _textOf(row['moneda'])?.toUpperCase();
    AiRejectedRow reject(AiRowError error) => AiRejectedRow(
      error,
      ref: ref,
      concept: concept,
      amount: amount,
      currency: currency,
    );

    final type = _types[_textOf(row['tipo'])?.toLowerCase()];
    if (type == null) return reject(AiRowError.type);
    if (amount == null) return reject(AiRowError.amount);
    if (currency == null || !currencies.contains(capturedCurrency(currency))) {
      return reject(AiRowError.currency);
    }

    final written = _dateOf(row['fecha']);
    if (written == null) return reject(AiRowError.date);
    var (date, hasTime) = written;
    if (DateUtils.dateOnly(date).isAfter(DateUtils.dateOnly(now))) {
      return reject(AiRowError.futureDate);
    }
    // The models do not know the time: what is of today has just happened. One
    // that has not come yet is made up
    final isTimeKnown = hasTime && !date.isAfter(now);
    if (DateUtils.isSameDay(date, now) && !isTimeKnown) date = now;

    final isTransfer = type == TransactionType.transfer;
    var (account, isClosed) = _accountOf(_textOf(row['cuenta']));
    Account? destination;
    if (isTransfer) {
      final (found, isDestinationClosed) = _accountOf(
        _textOf(row['cuenta_destino']),
      );
      destination = found;
      isClosed |= isDestinationClosed;
    }
    if (isClosed) return reject(AiRowError.closedAccount);
    // Saving accounts only take transfers
    if (!isTransfer && account?.type == AccountType.saving) account = null;
    if (destination != null && destination.id == account?.id) {
      destination = null;
    }

    double? received;
    if (isTransfer) {
      final written = row['importe_destino'];
      received = _amountOf(written);
      if (destination != null) {
        if (destination.currencyId == capturedCurrency(currency)) {
          // What arrives can have lost a fee, but it can not be more. What was
          // written and can not be read is not the amount sent
          if (!isAiValueWritten(written)) received = amount;
          if (received != null && received > amount) received = null;
        } else if (received == amount) {
          // The same number in another currency is not what arrived
          received = null;
        }
      }
    }

    // Before the opening of the account it can not be saved: the review tells
    date =
        resolveTransactionDate(date, [?account, ?destination], now: now) ??
        date;
    if (!isTimeKnown) {
      date = _withinCorrections(date, [account, if (isTransfer) destination]);
    }

    final category = isTransfer
        ? null
        : _categoryOf(_textOf(row['categoria']), type);

    return AiValidRow(
      TransactionProposal.newProposal(
        accountId: account?.id,
        amount: amount,
        currencyId: currency,
        date: date,
        type: type,
        counterpartyName: concept,
        bankRef: ref,
        rawText: AiBlock.textOf(row),
        channel: CaptureChannel.ai,
        sender: sender,
        confidence: 0.8,
        proposedCategoryId: category?.id,
        receivingAccountId: destination?.id,
        valueInDestiny: received,
      ),
    );
  }

  /// Without a time, what is of the day of a balance correction is taken as
  /// part of it: counting it again would be worse. An account of [involved]
  /// that is not known can be any of them.
  DateTime _withinCorrections(DateTime date, List<Account?> involved) {
    final ids = involved.contains(null)
        ? accounts.map((a) => a.id)
        : involved.nonNulls.map((a) => a.id);

    return ids
        .map((id) => correctedAt[id])
        .nonNulls
        .where((correction) => DateUtils.isSameDay(correction.toLocal(), date))
        .fold(
          date,
          (first, correction) =>
              correction.isBefore(first) ? correction : first,
        );
  }

  static String? _textOf(Object? value, {int maxLength = 100}) {
    final text = value is String ? value.trim() : '';
    // By characters: half of an emoji can not be drawn
    return text.isEmpty ? null : text.characters.take(maxLength).toString();
  }

  static final _number = RegExp(r'^\d+(\.\d+)?$');

  /// A text like "1.500" is as likely one and a half as fifteen hundred.
  static final _thousands = RegExp(r'^[1-9]\d{0,2}(\.\d{3})+$');

  /// Null if it is not a positive number.
  static double? _amountOf(Object? value) {
    final text = value is String ? value.trim() : '';
    final amount = value is num
        ? value.toDouble()
        : _number.hasMatch(text) && !_thousands.hasMatch(text)
        ? double.parse(text)
        : null;
    return amount != null && amount.isFinite && amount > 0 ? amount : null;
  }

  static final _dateFormat = RegExp(
    r'^(\d{4})-(\d\d)-(\d\d)'
    r'(?:[T ](\d\d):(\d\d)(?::\d\d(?:\.\d+)?)?(?:Z|[+-]\d\d:?\d\d)?)?$',
  );

  /// The moment written in [value], and whether it says the time. Without one it
  /// is the noon of that day.
  static (DateTime, bool)? _dateOf(Object? value) {
    final match = value is String ? _dateFormat.firstMatch(value.trim()) : null;
    if (match == null) return null;

    int part(int i) => int.parse(match[i]!);
    final hasTime = match[4] != null;
    final date = DateTime(
      part(1),
      part(2),
      part(3),
      hasTime ? part(4) : 12,
      hasTime ? part(5) : 0,
    );
    // DateTime moves what does not exist, like the 31st of June
    return date.month == part(2) && date.day == part(3)
        ? (date, hasTime)
        : null;
  }

  /// The one of [items] that is named [said], or null if it is none or several.
  static T? _named<T>(String said, Iterable<T> items, String Function(T) name) {
    final exact = _exact(said, items, name);
    if (exact != null) return exact;

    final normalized = LearnedChoices.normalizedPayee(said);
    if (normalized == null) return null;
    final similar = items.where(
      (item) => LearnedChoices.normalizedPayee(name(item)) == normalized,
    );
    return similar.length == 1 ? similar.first : null;
  }

  /// [_named] with the very name, capitals aside.
  static T? _exact<T>(String said, Iterable<T> items, String Function(T) name) {
    // Nothing is left of "(USD)": no name is that
    if (said.isEmpty) return null;
    final exact = items.where(
      (item) => name(item).trim().toLowerCase() == said.toLowerCase(),
    );
    return exact.length == 1 ? exact.first : null;
  }

  static final _brackets = RegExp(r'\s*[(\[][^()\[\]]*[)\]]$');

  /// The account that [said] names, and whether it only names a closed one.
  (Account?, bool) _accountOf(String? said) {
    if (said == null) return (null, false);

    // The AI was not told about the ones that the user left out
    final told = accounts
        .where((a) => !choices.excludedAccounts.contains(a.id))
        .toList();
    // The instructions leave out the numbers of the names
    String cleanName(Account a) => shareableName(a.name);

    // The models also copy what the instructions write after a name
    final names = {said, said.replaceFirst(_brackets, '')};
    for (final name in names) {
      final account =
          // What the instructions call each one
          _named(name, told, (a) => choices.nicknames[a.id] ?? cleanName(a)) ??
          _named(name, told, (a) => a.name) ??
          // One that was left out is only known by its very name
          _exact(name, accounts, (a) => a.name) ??
          // Also one that the user renamed
          _named(name, told, cleanName);
      if (account != null) return (account, false);
    }

    return (
      null,
      names.any((name) => _named(name, closedAccounts, (a) => a.name) != null),
    );
  }

  Category? _categoryOf(String? said, TransactionType type) {
    if (said == null) return null;
    final valid = categories.where(
      (c) => c.type.matchWithTransactionType(type),
    );

    // Also as "Parent > Child", and without the numbers that the instructions
    // leave out
    final child = said.split(RegExp('[>›]')).last.trim();
    return _named(said, valid, (c) => c.name) ??
        _named(child, valid, (c) => c.name) ??
        _named(child, valid, (c) => shareableName(c.name));
  }
}
