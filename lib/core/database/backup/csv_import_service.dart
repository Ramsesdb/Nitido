import 'dart:async';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:intl/intl.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/core/services/supported_icon/supported_icon_service.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The index of the column of each field.
class CsvColumns {
  const CsvColumns({
    this.amount,
    this.account,
    this.currency,
    this.date,
    this.category,
    this.notes,
    this.title,
    this.isNitidoFile = false,
  });

  /// Guesses the columns by their names.
  factory CsvColumns.fromHeaders(List<String> headers) {
    final names = headers.map((name) => name.trim().toLowerCase()).toList();

    int? find(List<String> options, {int? except}) => names.indexed
        .firstWhereOrNull(
          (item) => item.$1 != except && options.contains(item.$2),
        )
        ?.$1;

    // The names that the banks use
    const descriptions = [
      'descripción',
      'descripcion',
      'description',
      'concepto',
      'detalle',
      'detalles',
    ];
    final title = find(['título', 'titulo', 'title']) ?? find(descriptions);

    return CsvColumns(
      amount: find(['monto', 'importe', 'cantidad', 'amount']),
      account: find(['cuenta', 'account']),
      currency: find(['moneda', 'divisa', 'currency']),
      date: find(['fecha', 'date']),
      category: find(['categoría', 'categoria', 'category']),
      notes:
          find(['donante / nota', 'nota', 'notas', 'note', 'notes']) ??
          find([...descriptions, 'referencia', 'reference'], except: title),
      title: title,
      isNitidoFile: const ListEquality<String>().equals(
        headers.take(_requiredHeaders.length).toList(),
        _requiredHeaders,
      ),
    );
  }

  /// The ones that all the versions of the app have exported
  static final _requiredHeaders = BackupDatabaseService.csvHeaders
      .take(8)
      .toList();

  final int? amount;
  final int? account;
  final int? currency;
  final int? date;
  final int? category;
  final int? notes;
  final int? title;

  /// If the app exported the file, so it also has the type, status, tags and ID.
  final bool isNitidoFile;
}

class CsvImportResult {
  const CsvImportResult({
    required this.imported,
    required this.duplicates,
    required this.skippedTransferRows,
    this.possibleDuplicates = 0,
  });

  /// Number of transactions created
  final int imported;

  /// Number of transactions that were already in the app
  final int duplicates;

  /// Rows of transfers without the row of the other account
  final int skippedTransferRows;

  /// Transactions that could be in the app or not, as the file only has their
  /// day and amount. If there is any, nothing was saved: the user has to decide.
  final int possibleDuplicates;
}

class CsvImportService {
  CsvImportService({AppDB? db}) : db = db ?? AppDB.instance;

  final AppDB db;

  static const _dateFormats = [
    'yyyy-MM-dd HH:mm:ss',
    "yyyy-MM-dd'T'HH:mm:ss",
    'yyyy-MM-dd HH:mm',
    'yyyy-MM-dd',
    'dd/MM/yyyy HH:mm:ss',
    BackupDatabaseService.csvDateFormat,
    'dd/MM/yyyy',
    'dd-MM-yyyy',
    'dd.MM.yyyy',
    'MM/dd/yyyy HH:mm',
    'MM/dd/yyyy',
    'dd/MM/yy',
  ];

  /// The first of the usual formats that all the [dates] have, if any.
  static String? detectDateFormat(Iterable<String> dates) {
    if (dates.isEmpty) return null;

    return _dateFormats.firstWhereOrNull(
      (format) => dates.every((date) => _parseDate(date, format) != null),
    );
  }

  /// An ISO date with fractions of a second and/or a time zone
  static final _isoDate = RegExp(
    r'^(\d{4}-\d\d-\d\d[T ]\d\d:\d\d:\d\d)([.,]\d+)?(Z|[+-]\d\d:?\d\d)?$',
  );

  static DateTime? _parseDate(String text, String format) {
    text = text.trim();
    final iso = format.startsWith('yyyy-MM-dd') && format.endsWith('HH:mm:ss')
        ? _isoDate.firstMatch(text)
        : null;

    try {
      final date = DateFormat(format, 'en_US').parseStrict(iso?[1] ?? text);

      // `yyyy` also accepts years of two digits, as the first century
      if (date.year < 1900) return null;

      return iso?[3] == null ? date : DateTime.parse(text).toLocal();
    } on FormatException {
      return null;
    }
  }

  /// The decimal separator (`.` or `,`) of a column, or null when it is not
  /// possible to know it: "1.234" could be both 1234 and 1.234.
  static String? detectDecimalSeparator(Iterable<String> amounts) {
    final decimals = <String>{};
    var isAmbiguous = false;

    for (final amount in amounts) {
      final separators = RegExp('[.,]')
          .allMatches(_splitAmount(amount)?.number ?? '')
          .map((match) => match[0]!)
          .toList();
      if (separators.isEmpty) continue;

      final number = _splitAmount(amount)!.number;
      final last = separators.last;
      final other = last == '.' ? ',' : '.';

      if (separators.toSet().length == 2) {
        decimals.add(last);
      } else if (separators.length > 1) {
        decimals.add(other);
      } else if (RegExp(r'^[1-9]\d{0,2}[.,]\d{3}$').hasMatch(number)) {
        isAmbiguous = true;
      } else {
        decimals.add(last);
      }
    }

    if (decimals.length == 1) return decimals.single;
    return decimals.isEmpty && !isAmbiguous ? '.' : null;
  }

  /// Reads an amount such as `-1.234,56`, `Bs. 1,234.56` or `(20.00)`. Returns
  /// null if it is not valid.
  static double? parseAmount(String text, String decimalSeparator) {
    final parts = _splitAmount(text);
    if (parts == null) return null;

    final decimal = RegExp.escape(decimalSeparator);
    final thousands = RegExp.escape(decimalSeparator == '.' ? ',' : '.');

    final isValid = RegExp(
      '^(\\d+|\\d{1,3}($thousands\\d{3})+)?($decimal\\d*)?\$',
    ).hasMatch(parts.number);
    if (!isValid) return null;

    final value = double.tryParse(
      parts.number
          .replaceAll(decimalSeparator == '.' ? ',' : '.', '')
          .replaceAll(decimalSeparator, '.'),
    );

    return value == null || !parts.isNegative ? value : -value;
  }

  /// Splits the number from its sign and its currency.
  static ({String number, bool isNegative})? _splitAmount(String text) {
    const currency = r'(?:[A-Za-z]{0,3}[$€£¥]|[A-Za-z]{1,3}\.?)?';

    final match =
        RegExp(
          '^([-+(]?)$currency([-+]?)([.,]?\\d[\\d.,]*)$currency([-)]?)\$',
        ).firstMatch(
          text.replaceAll('\u2212', '-').replaceAll(RegExp(r"[\s']"), ''),
        );
    if (match == null) return null;

    final signs = '${match[1]}${match[2]}${match[4]}';
    if (!const ['', '-', '+', '()'].contains(signs)) return null;

    return (number: match[3]!, isNegative: signs == '-' || signs == '()');
  }

  /// Creates the transactions of the [rows] (the first one has the headers),
  /// and the accounts and tags that they need. If there is an error in any of
  /// them, it throws a [FormatException] and nothing is saved.
  ///
  /// The user decides what to do with the [CsvImportResult.possibleDuplicates].
  /// Without [skipPossibleDuplicates], nothing is saved if there is any.
  Future<CsvImportResult> importRows(
    List<List<String>> rows, {
    required CsvColumns columns,
    required String decimalSeparator,
    required String dateFormat,
    required CategoryInDB defaultCategory,
    AccountInDB? defaultAccount,
    bool? skipPossibleDuplicates,
  }) async {
    final preferredCurrency =
        (await CurrencyService.instance.ensureAndGetPreferredCurrency().first)
            .code;

    final (data, result) = await db.transaction(() async {
      final data = _CsvImport(
        columns: columns,
        decimalSeparator: decimalSeparator,
        dateFormat: dateFormat,
        defaultCategory: defaultCategory,
        defaultAccount: defaultAccount,
        skipPossibleDuplicates: skipPossibleDuplicates,
        preferredCurrency: preferredCurrency,
        currencies: {
          for (final item in await db.select(db.currencies).get()) item.code,
        },
        accounts: await db.select(db.accounts).get(),
        categories: await db.select(db.categories).get(),
        tags: await db.select(db.tags).get(),
        transactions: await db.select(db.transactions).get(),
      );

      final result = data.read(rows);
      if (result.possibleDuplicates > 0) return (null, result);

      await db.batch((batch) {
        batch.insertAll(db.accounts, data.newAccounts);
        batch.insertAll(db.tags, data.newTags);
        batch.insertAll(db.transactions, data.newTransactions);
        batch.insertAll(
          db.transactionTags,
          data.newTransactionTags,
          mode: InsertMode.insertOrIgnore,
        );
      });

      // To update the getAccountsData() function results
      db.markTablesUpdated([db.accounts, db.transactions]);

      return (data, result);
    });

    // Not before, as the transaction could still be reverted
    if (data != null) unawaited(_push(data));

    return result;
  }

  Future<void> _push(_CsvImport data) async {
    final sync = FirebaseSyncService.instance;

    for (final account in data.newAccounts) {
      await sync.pushAccount(account);
    }
    for (final tag in data.newTags) {
      await sync.pushTag(tag);
    }
    for (final transaction in data.newTransactions) {
      await sync.pushTransaction(transaction);
    }
    if (data.newTransactionTags.isNotEmpty) await sync.pushTransactionTags();
  }
}

/// A row with its values already read.
class _Row {
  _Row({
    required this.account,
    required this.amount,
    required this.date,
    required this.categoryId,
    required this.title,
    required this.notes,
    required this.type,
    required this.status,
    required this.tags,
    required this.id,
  });

  final AccountInDB account;
  final double amount;
  final DateTime date;
  final String categoryId;
  final String? title;
  final String? notes;
  final TransactionType type;
  final TransactionStatus? status;
  final List<String> tags;
  final String? id;
}

/// Prepares everything in memory, without writing in the database.
class _CsvImport {
  _CsvImport({
    required this.columns,
    required this.decimalSeparator,
    required this.dateFormat,
    required this.defaultCategory,
    required this.defaultAccount,
    required this.skipPossibleDuplicates,
    required this.preferredCurrency,
    required this.currencies,
    required List<AccountInDB> accounts,
    required List<CategoryInDB> categories,
    required List<TagInDB> tags,
    required List<TransactionInDB> transactions,
  }) : _accounts = {for (final item in accounts) _key(item.name): item},
       _categories = {for (final item in categories) _key(item.name): item},
       _tags = {for (final item in tags) _key(item.name): item},
       _existingById = {for (final item in transactions) item.id: item} {
    for (final item in transactions) {
      _existing.update(_contentOf(item), (n) => n + 1, ifAbsent: () => 1);
    }
  }

  final CsvColumns columns;
  final String decimalSeparator;
  final String dateFormat;
  final CategoryInDB defaultCategory;
  final AccountInDB? defaultAccount;
  final bool? skipPossibleDuplicates;
  final String preferredCurrency;
  final Set<String> currencies;

  final Map<String, AccountInDB> _accounts;
  final Map<String, CategoryInDB> _categories;
  final Map<String, TagInDB> _tags;
  final Map<String, TransactionInDB> _existingById;

  /// How many transactions there are with the same content
  final _existing = <String, int>{};

  final newAccounts = <AccountInDB>[];
  final newTags = <TagInDB>[];
  final newTransactions = <TransactionInDB>[];
  final newTransactionTags = <TransactionTag>[];

  final _now = DateTime.now();

  static String _key(String name) => name.trim().toLowerCase();

  CsvImportResult read(List<List<String>> rows) {
    var duplicates = 0;
    var possibleDuplicates = 0;
    var skippedTransferRows = 0;

    final entries = <(_Row, _Row?)>[];
    final transfers = <String, List<_Row>>{};

    for (final (index, cells) in rows.indexed.skip(1)) {
      final row = _readRow(cells, number: index + 1);

      if (row.type.isIncomeOrExpense) {
        entries.add((row, null));
      } else if (row.id == null) {
        // The first versions of the app did not export the other account
        skippedTransferRows++;
      } else {
        transfers.putIfAbsent(row.id!, () => []).add(row);
      }
    }

    for (final pair in transfers.values) {
      if (pair.length != 2 ||
          pair[0].account.id == pair[1].account.id ||
          pair[0].amount * pair[1].amount > 0) {
        skippedTransferRows += pair.length;
        continue;
      }

      // The money leaves the first one, unless the file was sorted
      final [first, second] = pair;
      entries.add(
        first.amount > 0 || second.amount < 0
            ? (second, first)
            : (first, second),
      );
    }

    // First the ones whose ID is known, so the rest are not taken for them
    final (known, others) = (
      entries.where((entry) => _existingById.containsKey(entry.$1.id)),
      entries.where((entry) => !_existingById.containsKey(entry.$1.id)),
    );

    for (final (row, destiny) in [...known, ...others]) {
      final transaction = _buildTransaction(row, destiny);

      if (_isDuplicate(_existingById[row.id] ?? transaction)) {
        if (_isIdentifiable(row) || skipPossibleDuplicates == true) {
          duplicates++;
          continue;
        }
        if (skipPossibleDuplicates == null) {
          possibleDuplicates++;
          continue;
        }
      }

      newTransactions.add(transaction);
      for (final tag in row.tags) {
        newTransactionTags.add(
          TransactionTag(transactionID: transaction.id, tagID: _getTag(tag).id),
        );
      }
    }

    if (possibleDuplicates > 0) {
      return CsvImportResult(
        imported: 0,
        duplicates: duplicates,
        skippedTransferRows: skippedTransferRows,
        possibleDuplicates: possibleDuplicates,
      );
    }

    _removeUnusedAccounts();

    return CsvImportResult(
      imported: newTransactions.length,
      duplicates: duplicates,
      skippedTransferRows: skippedTransferRows,
    );
  }

  _Row _readRow(List<String> cells, {required int number}) {
    final errors = t.backup.import.manual_import.errors;

    String cell(int? column) => column == null ? '' : cells[column].trim();
    String? textOrNull(int? column) =>
        cell(column).isEmpty ? null : cells[column!];

    // Columns that only the files of the app have
    String appCell(String header) {
      final column = BackupDatabaseService.csvHeaders.indexOf(header);
      return columns.isNitidoFile && column < cells.length ? cell(column) : '';
    }

    final amountText = cell(columns.amount);
    final amount = CsvImportService.parseAmount(amountText, decimalSeparator);
    if (amount == null) {
      throw FormatException(errors.amount(row: number, x: amountText));
    }

    final dateText = cell(columns.date);
    final date = columns.date == null
        ? _now
        : CsvImportService._parseDate(dateText, dateFormat);
    if (date == null) {
      throw FormatException(
        errors.date(row: number, x: dateText, format: dateFormat),
      );
    }

    final currency = cell(columns.currency).toUpperCase();
    if (currency.isNotEmpty && !currencies.contains(currency)) {
      throw FormatException(errors.currency(row: number, x: currency));
    }

    final type =
        BackupDatabaseService.csvTypes.entries
            .firstWhereOrNull((entry) => entry.value == appCell('Tipo'))
            ?.key ??
        (amount < 0 ? TransactionType.expense : TransactionType.income);

    final status = appCell('Estado');
    final id = appCell('ID');

    return _Row(
      account: _getAccount(cell(columns.account), currency, row: number),
      amount: amount,
      date: date,
      categoryId: _getCategoryId(cell(columns.category)),
      title: textOrNull(columns.title),
      notes: textOrNull(columns.notes),
      type: type,
      status: status == BackupDatabaseService.csvRecurrentStatus
          ? TransactionStatus.pending
          : BackupDatabaseService.csvStatuses.entries
                .firstWhereOrNull((entry) => entry.value == status)
                ?.key,
      tags: appCell('Etiquetas')
          .split(BackupDatabaseService.csvTagSeparator)
          .where((tag) => tag.trim().isNotEmpty)
          .toList(),
      id: id.isEmpty ? null : id,
    );
  }

  /// The account with that name, the default one, or a new one. It is always in
  /// the [currency] of the row: 3650 bolivars are not 3650 dollars.
  AccountInDB _getAccount(String name, String currency, {required int row}) {
    final account = _accounts[_key(name)] ?? defaultAccount;

    if (account != null) {
      if (currency.isEmpty || account.currencyId == currency) return account;

      throw FormatException(
        t.backup.import.manual_import.errors.currency_mismatch(
          row: row,
          x: currency,
          account: account.name,
          y: account.currencyId,
        ),
      );
    }

    if (name.isEmpty) {
      final newName = 'Account imported $currency'.trim();
      final existing = _accounts[_key(newName)];

      return existing ?? _createAccount(newName, currency);
    }

    return _createAccount(name, currency);
  }

  AccountInDB _createAccount(String name, String currency) {
    final account = AccountInDB(
      id: generateUUID(),
      name: name,
      iniValue: 0,
      displayOrder: 10,
      date: _now,
      type: AccountType.normal,
      iconId: SupportedIconService.instance.defaultSupportedIcon.id,
      currencyId: currency.isEmpty ? preferredCurrency : currency,
    );

    newAccounts.add(account);
    return _accounts[_key(name)] = account;
  }

  /// Removes the new accounts without transactions, because all of theirs were
  /// skipped, and opens the rest on the date of their first transaction.
  void _removeUnusedAccounts() {
    final firstDates = <String, DateTime>{};

    for (final transaction in newTransactions) {
      for (final id in [
        transaction.accountID,
        ?transaction.receivingAccountID,
      ]) {
        final current = firstDates[id];
        if (current == null || transaction.date.isBefore(current)) {
          firstDates[id] = transaction.date;
        }
      }
    }

    final used = [
      for (final account in newAccounts)
        if (firstDates[account.id] case final date?)
          account.copyWith(date: date.isBefore(_now) ? date : _now),
    ];
    newAccounts
      ..clear()
      ..addAll(used);
  }

  /// Finds a category by its name, or by a path like the exported ones: `Food >
  /// Groceries`. The names are unique, also between subcategories.
  String _getCategoryId(String name) =>
      (_categories[_key(name)] ??
              _categories[_key(name.split(' > ').last)] ??
              defaultCategory)
          .id;

  TagInDB _getTag(String name) => _tags.putIfAbsent(_key(name), () {
    final tag = TagInDB(
      id: generateUUID(),
      name: name.trim(),
      color: '4385be',
      displayOrder: 10,
    );

    newTags.add(tag);
    return tag;
  });

  TransactionInDB _buildTransaction(_Row row, _Row? destiny) {
    final value = destiny == null ? row.amount : -row.amount;
    final hasOtherValue =
        destiny != null &&
        (destiny.amount != value ||
            destiny.account.currencyId != row.account.currencyId);

    return TransactionInDB(
      id: generateUUID(),
      date: row.date,
      type: row.type,
      accountID: row.account.id,
      receivingAccountID: destiny?.account.id,
      value: value,
      valueInDestiny: hasOtherValue ? destiny.amount : null,
      isHidden: false,
      categoryID: destiny == null ? row.categoryId : null,
      notes: row.notes,
      title: row.title,
      // Always set an explicit status. A NULL status silently hides the
      // transaction from stats/budgets/goals (SQL `status IN (...)`
      // never matches NULL). Mirrors the manual form convention.
      status:
          row.status ??
          (row.date.isAfter(_now)
              ? TransactionStatus.pending
              : TransactionStatus.reconciled),
      createdAt: _now,
    );
  }

  /// Whether the transaction was already in the app before this import. There
  /// can be some equal ones in the same day, so each one only counts once.
  bool _isDuplicate(TransactionInDB transaction) {
    final isKnown = _existingById.containsKey(transaction.id);
    if (columns.date == null) return isKnown;

    final content = _contentOf(transaction);
    final remaining = _existing[content] ?? 0;
    if (remaining > 0) _existing[content] = remaining - 1;

    return isKnown || remaining > 0;
  }

  /// If the row says more than its day, account and amount. Without that, two
  /// different payments of the same day look the same.
  bool _isIdentifiable(_Row row) =>
      columns.isNitidoFile ||
      row.title != null ||
      row.notes != null ||
      row.date != DateUtils.dateOnly(row.date);

  late final _dateFormatter = DateFormat(dateFormat, 'en_US');

  /// The date is compared in the format of the file, that may not have the time
  String _contentOf(TransactionInDB transaction) => [
    _dateFormatter.format(transaction.date),
    transaction.accountID,
    transaction.receivingAccountID,
    transaction.value.toStringAsFixed(8),
    if (transaction.type.isTransfer)
      (transaction.valueInDestiny ?? transaction.value).toStringAsFixed(8),
    transaction.title?.trim() ?? '',
    transaction.notes?.replaceAll('\r\n', '\n').trim() ?? '',
  ].join('\u0000');
}
