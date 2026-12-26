import 'package:collection/collection.dart';
import 'package:nitido/core/constants/fallback_categories.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/utils/uuid.dart';

import '../ai_tool.dart';
import '../ai_tool_data.dart';
import '../transaction_draft.dart';

/// Tool that creates a single income or expense transaction.
///
/// In [AiToolExecMode.propose] mode (used by quick-expense voice capture),
/// the tool returns a [TransactionProposal] without writing to Drift — the
/// review sheet commits after user confirmation.
///
/// In [AiToolExecMode.commit] mode (used by the chat agent after explicit
/// approval), the tool writes directly via `TransactionService.insertTransaction`.
///
/// The user can still correct a proposal, so a wrong account, category or date
/// is replaced there. What is approved in the chat can not be corrected: there it
/// is an error, and the model has to ask.
class CreateTransactionTool implements AiWriteTool {
  final AiToolExecMode execMode;
  final CaptureChannel captureChannel;
  final AccountService _accountService;
  final TransactionService _transactionService;

  CreateTransactionTool({
    this.execMode = AiToolExecMode.propose,
    this.captureChannel = CaptureChannel.voice,
    AccountService? accountService,
    TransactionService? transactionService,
  }) : _accountService = accountService ?? AccountService.instance,
       _transactionService = transactionService ?? TransactionService.instance;

  @override
  String get name => 'create_transaction';

  @override
  String get description =>
      'Crea una transaccion de ingreso o gasto. Requiere monto, tipo y cuenta. '
      'El monto es siempre positivo; el signo se aplica segun el tipo.';

  @override
  bool get isMutating => true;

  @override
  Map<String, dynamic> get parametersSchema => {
    'type': 'object',
    'properties': {
      'amount': {
        'type': 'number',
        'description':
            'Monto absoluto positivo. Para gastos el signo se aplica automaticamente.',
      },
      'type': {
        'type': 'string',
        'enum': ['income', 'expense'],
        'description': 'Tipo de transaccion.',
      },
      'accountId': {
        'type': 'string',
        'description':
            'ID de la cuenta. Omitelo si el usuario no menciona una cuenta: la '
            'app elige una en la divisa dicha.',
      },
      'categoryId': {
        'type': 'string',
        'description':
            'ID exacto de una categoria de la lista, del mismo tipo que la '
            'transaccion. Si se omite, se usa "Otros".',
      },
      'title': {
        'type': 'string',
        'description': 'Titulo corto de la transaccion.',
      },
      'notes': {'type': 'string', 'description': 'Notas extendidas.'},
      'date': {
        'type': 'string',
        'description': 'Fecha ISO 8601; por defecto ahora.',
      },
      'currency': {
        'type': 'string',
        'description':
            'Codigo ISO 4217 en mayusculas (USD, VES, EUR, COP). '
            'Completalo SOLO si el usuario menciona la divisa explicitamente '
            '(dolares, bolivares, euros...). Si se omite, se asume la divisa '
            'de la cuenta. Si es distinta a la de la cuenta, la app convierte '
            'el monto con su tasa: no lo conviertas tu.',
      },
    },
    'required': ['amount', 'type'],
    'additionalProperties': false,
  };

  bool get _isProposal => execMode == AiToolExecMode.propose;

  @override
  Future<AiToolResult> execute(Map<String, dynamic> args) async {
    final resolved = await resolve(args);

    return resolved is AiToolResultDraft && !_isProposal
        ? commit(resolved.draft)
        : resolved;
  }

  /// In [AiToolExecMode.propose] mode returns a [AiToolResultProposal], with the
  /// amount as it was said: the review sheet converts it.
  @override
  Future<AiToolResult> resolve(Map<String, dynamic> args) async {
    final saidAmount = (args['amount'] as num?)?.toDouble();
    if (saidAmount == null || saidAmount <= 0) {
      return AiToolResult.error(
        'amount is required and must be > 0.',
        code: 'invalid_amount',
      );
    }

    final type = switch (args['type']) {
      'income' => TransactionType.income,
      'expense' => TransactionType.expense,
      _ => null,
    };
    if (type == null) {
      return AiToolResult.error(
        'type is required: income|expense.',
        code: 'invalid_type',
      );
    }

    final visible = (await readAccountsForAi(_accountService)).visible;
    final accounts = visible.where(
      (a) => a.closingDate == null && a.type != AccountType.saving,
    );
    if (accounts.isEmpty) {
      return AiToolResult.error(
        'No open account available.',
        code: 'no_account',
      );
    }

    final accountId = _textOf(args['accountId']);
    var currencyArg = _textOf(args['currency'])?.toUpperCase();

    var account = accounts.firstWhereOrNull((a) => a.id == accountId);
    if (account == null && (accountId == null || _isProposal)) {
      // The amount is still in the currency of the account that can not be used
      currencyArg ??= visible
          .firstWhereOrNull((a) => a.id == accountId)
          ?.currency
          .code
          .toUpperCase();
      account =
          accounts.firstWhereOrNull(
            (a) => a.currency.code.toUpperCase() == currencyArg,
          ) ??
          accounts.first;
    }
    if (account == null) {
      return AiToolResult.error(
        'Account not found, closed, or a savings one, which only accepts '
        'transfers: $accountId',
        code: 'account_not_found',
      );
    }

    final now = DateTime.now();
    final dateArg = _textOf(args['date']);
    var date = dateArg == null ? now : parseAiDate(dateArg);

    if (_isProposal &&
        (date == null ||
            date.isBefore(now.subtract(const Duration(days: 7))))) {
      // The models make up dates of their training data. What is dictated just
      // happened.
      date = now;
    }
    if (date == null) {
      return AiToolResult.error('Invalid date: $dateArg', code: 'invalid_date');
    }
    date =
        resolveTransactionDate(date, [account], now: now) ??
        (_isProposal ? now : null);
    if (date == null) {
      return AiToolResult.error(
        'The account "${account.name}" was opened on ${account.date}, after '
        'that date. Ask the user.',
        code: 'date_before_account',
      );
    }

    final categories = await CategoryService.instance.getCategories().first;
    final categoryId = _textOf(args['categoryId']);
    final saidCategory = categories.firstWhereOrNull(
      (c) => c.id == categoryId && c.type.matchWithTransactionType(type),
    );
    if (categoryId != null && saidCategory == null && !_isProposal) {
      return AiToolResult.error(
        'There is no ${type.name} category with the id $categoryId. Use one of '
        'the list, or omit it.',
        code: 'invalid_category',
      );
    }
    final category =
        saidCategory ?? resolveFallbackCategorySync(type, categories);
    if (category == null && !_isProposal) {
      return AiToolResult.error(
        'The user has no ${type.name} categories.',
        code: 'no_category',
      );
    }

    final title = _textOf(args['title']);
    final notes = _textOf(args['notes']);

    if (_isProposal) {
      return AiToolResult.proposal(
        TransactionProposal.newProposal(
          accountId: account.id,
          amount: saidAmount,
          currencyId: currencyArg ?? '',
          date: date,
          type: type,
          counterpartyName: title,
          rawText: [title, notes].nonNulls.join(' - '),
          channel: captureChannel,
          confidence: 0.9,
          proposedCategoryId: category?.id,
        ),
      );
    }

    final saidCurrency = currencyArg ?? account.currency.code;
    final amount = await convertToAccountCurrency(
      saidAmount,
      from: saidCurrency,
      to: account.currency,
      date: date,
    );
    if (amount == null) {
      return AiToolResult.error(
        'The app has no rate from $saidCurrency to ${account.currency.code}. '
        'Ask the user for the amount in ${account.currency.code}. Never use '
        'the same number.',
        code: 'missing_rate',
      );
    }
    if (amount == 0) {
      return AiToolResult.error(
        '$saidAmount $saidCurrency is 0 in ${account.currency.code}.',
        code: 'invalid_amount',
      );
    }

    return AiToolResultDraft(
      TransactionDraft(
        transaction: TransactionInDB(
          id: generateUUID(),
          date: date,
          value: type == TransactionType.expense ? -amount : amount,
          isHidden: false,
          type: type,
          accountID: account.id,
          categoryID: category!.id,
          status: date.isAfter(now)
              ? TransactionStatus.pending
              : TransactionStatus.reconciled,
          title: title,
          notes: notes,
          createdAt: now,
        ),
        account: account,
        category: category,
        saidAmount: saidAmount,
        saidCurrency: saidCurrency,
      ),
    );
  }

  @override
  Future<AiToolResult> commit(TransactionDraft draft) async {
    final transaction = draft.transaction;
    await _transactionService.insertTransaction(transaction);

    return AiToolResult.ok({
      'id': transaction.id,
      'accountId': draft.account.id,
      'amount': transaction.value.abs(),
      'currency': draft.account.currency.code,
      'type': transaction.type.databaseValue,
      'categoryId': transaction.categoryID,
      'date': transaction.date.toIso8601String(),
      'status': transaction.status?.name,
      'committed': true,
    });
  }
}

String? _textOf(Object? arg) =>
    arg is String && arg.trim().isNotEmpty ? arg.trim() : null;
