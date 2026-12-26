import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/services/auto_import/review/imported_transaction.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// An account with the name that the AI is told.
typedef SharedAccount = ({Account account, String name});

/// Account numbers, documents and phones, also the ones partly hidden.
final _numbers = RegExp(r'\+?[\d*#][\d*#\s.\-]{2,}[\d*#]');
final _emails = RegExp(r'\S+@\S+');

/// What is left of them: empty brackets and marks at the end.
final _leftovers = RegExp(r'[(\[]\W*[)\]]|[\s\-·|:]+$');

/// [name] without the numbers or the emails that it may have.
String shareableName(String name) => name
    .replaceAll(_emails, '')
    .replaceAll(_numbers, '')
    .replaceAll(_leftovers, '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// The format that the AI has to write. Without data: pasted as it is, nothing
/// is added.
const _example =
    '{"v":1,"movimientos":[{"tipo":"gasto","importe":0,"moneda":"USD",'
    '"fecha":"AAAA-MM-DD","concepto":"","cuenta":null,"categoria":null,'
    '"cuenta_destino":null,"importe_destino":null,"nota":null}]}';

/// What the user saves in their AI, so that it writes what they tell it in a way
/// that the app can read.
String aiInstructions(
  Translations t, {
  required List<SharedAccount> accounts,
  required List<String> expenseCategories,
  required List<String> incomeCategories,
  required DateTime now,
}) {
  final texts = t.ai_paste.prompt;
  String list(List<String> names) => names.isEmpty ? '-' : names.join('; ');

  return [
    texts.intro,
    '',
    '```json',
    _example,
    '```',
    '',
    texts.rules,
    '',
    texts.accounts,
    for (final (:account, :name) in accounts)
      '- $name (${account.currency.code})',
    '',
    '${texts.expense_categories} ${list(expenseCategories)}',
    '${texts.income_categories} ${list(incomeCategories)}',
    '',
    texts.copied_on(date: DateFormat('yyyy-MM-dd').format(now)),
  ].join('\n');
}

/// The totals of [accounts] from the day [from] to the day [to], to ask an AI
/// about them. It does not have payees, notes or references.
///
/// [categoryName] tells how to call the category of a transaction.
Future<String> aiSummary(
  Translations t, {
  required List<SharedAccount> accounts,
  required DateTime from,
  required DateTime to,
  required String Function(MoneyTransaction) categoryName,
  required DateTime now,
}) async {
  final texts = t.ai_paste.summary_text;
  final day = DateFormat('dd/MM/yyyy');
  final dayAfter = DateTime(to.year, to.month, to.day + 1);
  final ids = {for (final a in accounts) a.account.id};

  final filters = await HiddenModeService.instance
      .applyTo(
        TransactionFilterSet(
          accountsIDs: ids,
          minDate: DateTime(from.year, from.month, from.day),
          maxDate: dayAfter,
          status: TransactionStatus.getStatusThatCountsForStats(null),
          isRecurrent: false,
        ),
      )
      .first;
  final transactions = await TransactionService.instance
      .getTransactions(filters: filters)
      .first;

  String money(double amount, String currency) =>
      '${formatImportAmount(amount)} $currency';

  final lines = <String>[];
  for (final (:account, :name) in accounts) {
    final currency = account.currency.code;
    double sum(TransactionType type) => transactions
        .where((t) => t.type == type && t.accountID == account.id)
        .map((t) => t.value.abs())
        .sum;
    final received = transactions
        .where((t) => t.receivingAccountID == account.id)
        .map((t) => t.valueInDestiny ?? t.value)
        .sum;
    final balance = await AccountService.instance
        .getNativeBalances(
          accountIds: [account.id],
          date: dayAfter.isAfter(now) ? null : dayAfter,
        )
        .first;

    final line = texts.account(
      name: name,
      currency: currency,
      income: money(sum(TransactionType.income), currency),
      expense: money(sum(TransactionType.expense), currency),
      sent: money(sum(TransactionType.transfer), currency),
      received: money(received, currency),
      date: day.format(to),
      balance: money(balance.values.sum, currency),
    );
    lines.add('- $line');
  }

  List<String> byCategory(TransactionType type) {
    final totals = <String, Map<String, double>>{};
    for (final t in transactions.where((t) => t.type == type)) {
      final ofCategory = totals.putIfAbsent(categoryName(t), () => {});
      final currency = t.account.currency.code;
      ofCategory[currency] = (ofCategory[currency] ?? 0) + t.value.abs();
    }

    String amounts(Map<String, double> sums) =>
        sums.entries.map((sum) => money(sum.value, sum.key)).join('; ');

    return [
      for (final MapEntry(key: name, value: sums) in totals.entries)
        '- $name: ${amounts(sums)}',
    ];
  }

  final expenses = byCategory(TransactionType.expense);
  final incomes = byCategory(TransactionType.income);

  return [
    texts.title(from: day.format(from), to: day.format(to)),
    '',
    texts.accounts,
    ...lines,
    if (expenses.isNotEmpty) ...['', texts.expenses, ...expenses],
    if (incomes.isNotEmpty) ...['', texts.incomes, ...incomes],
    '',
    texts.only_totals,
  ].join('\n');
}
