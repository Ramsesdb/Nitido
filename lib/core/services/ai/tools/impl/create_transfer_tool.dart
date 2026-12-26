import 'package:collection/collection.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/utils/uuid.dart';

import '../ai_tool.dart';
import '../ai_tool_data.dart';
import '../transaction_draft.dart';

/// Tool that creates a transfer between two accounts, once the user approved it
/// in the chat.
class CreateTransferTool implements AiWriteTool {
  final AccountService _accountService;
  final TransactionService _transactionService;

  CreateTransferTool({
    AccountService? accountService,
    TransactionService? transactionService,
  }) : _accountService = accountService ?? AccountService.instance,
       _transactionService = transactionService ?? TransactionService.instance;

  @override
  String get name => 'create_transfer';

  @override
  String get description =>
      'Crea una transferencia entre dos cuentas del usuario. Requiere monto, '
      'cuenta origen y cuenta destino. Si las monedas difieren, la app calcula '
      'con su tasa el monto que llega.';

  @override
  bool get isMutating => true;

  @override
  Map<String, dynamic> get parametersSchema => {
    'type': 'object',
    'properties': {
      'amount': {
        'type': 'number',
        'description':
            'Monto positivo que sale de la cuenta origen, en su divisa.',
      },
      'fromAccountId': {
        'type': 'string',
        'description': 'ID de la cuenta origen.',
      },
      'toAccountId': {
        'type': 'string',
        'description': 'ID de la cuenta destino.',
      },
      'valueInDestiny': {
        'type': 'number',
        'description':
            'Monto que llega a la cuenta destino, en su divisa. Pasalo SOLO si '
            'el usuario lo dice.',
      },
      'title': {'type': 'string', 'description': 'Titulo corto opcional.'},
      'notes': {
        'type': 'string',
        'description': 'Notas extendidas opcionales.',
      },
      'date': {
        'type': 'string',
        'description': 'Fecha ISO 8601; por defecto ahora.',
      },
    },
    'required': ['amount', 'fromAccountId', 'toAccountId'],
    'additionalProperties': false,
  };

  @override
  Future<AiToolResult> execute(Map<String, dynamic> args) async {
    final resolved = await resolve(args);

    return resolved is AiToolResultDraft ? commit(resolved.draft) : resolved;
  }

  @override
  Future<AiToolResult> resolve(Map<String, dynamic> args) async {
    final amount = (args['amount'] as num?)?.toDouble();
    if (amount == null || amount <= 0) {
      return AiToolResult.error(
        'amount is required and must be > 0.',
        code: 'invalid_amount',
      );
    }

    final fromId = args['fromAccountId'];
    final toId = args['toAccountId'];
    if (fromId == null || toId == null) {
      return AiToolResult.error(
        'fromAccountId and toAccountId are required.',
        code: 'missing_account',
      );
    }
    if (fromId == toId) {
      return AiToolResult.error(
        'fromAccountId must differ from toAccountId.',
        code: 'same_account',
      );
    }

    final accounts = (await readAccountsForAi(
      _accountService,
    )).visible.where((a) => a.closingDate == null);
    final from = accounts.firstWhereOrNull((a) => a.id == fromId);
    final to = accounts.firstWhereOrNull((a) => a.id == toId);
    if (from == null || to == null) {
      return AiToolResult.error(
        'Account not found or closed: ${from == null ? fromId : toId}',
        code: 'account_not_found',
      );
    }

    final now = DateTime.now();
    final dateArg = args['date'];
    final saidDate = dateArg == null ? now : parseAiDate(dateArg);
    if (saidDate == null) {
      return AiToolResult.error('Invalid date: $dateArg', code: 'invalid_date');
    }
    final date = resolveTransactionDate(saidDate, [from, to], now: now);
    if (date == null) {
      return AiToolResult.error(
        '"${from.name}" was opened on ${from.date}, and "${to.name}" on '
        '${to.date}, after that date. Ask the user.',
        code: 'date_before_account',
      );
    }

    final saidValueInDestiny = (args['valueInDestiny'] as num?)?.toDouble();
    if (saidValueInDestiny != null && saidValueInDestiny <= 0) {
      return AiToolResult.error(
        'valueInDestiny must be > 0.',
        code: 'invalid_amount',
      );
    }
    final valueInDestiny =
        saidValueInDestiny ??
        await convertToAccountCurrency(
          amount,
          from: from.currency.code,
          to: to.currency,
          date: date,
        );
    if (valueInDestiny == null) {
      return AiToolResult.error(
        'The app has no rate from ${from.currency.code} to '
        '${to.currency.code}. Ask the user how much arrives, and pass it in '
        'valueInDestiny. Never use the same number.',
        code: 'missing_rate',
      );
    }
    if (valueInDestiny == 0) {
      return AiToolResult.error(
        '$amount ${from.currency.code} is 0 in ${to.currency.code}.',
        code: 'invalid_amount',
      );
    }

    String? textOf(Object? arg) =>
        arg is String && arg.trim().isNotEmpty ? arg.trim() : null;

    return AiToolResultDraft(
      TransactionDraft(
        transaction: TransactionInDB(
          id: generateUUID(),
          date: date,
          value: amount,
          isHidden: false,
          type: TransactionType.transfer,
          accountID: from.id,
          receivingAccountID: to.id,
          valueInDestiny: valueInDestiny,
          status: date.isAfter(now)
              ? TransactionStatus.pending
              : TransactionStatus.reconciled,
          title: textOf(args['title']),
          notes: textOf(args['notes']),
          createdAt: now,
          // When a pending transfer is accepted, its amounts are updated to the
          // rate of that day unless the user chose them
          exchangeRateApplied: saidValueInDestiny == null
              ? null
              : saidValueInDestiny / amount,
          exchangeRateSource: saidValueInDestiny == null
              ? null
              : RateSource.manual.dbValue,
        ),
        account: from,
        receivingAccount: to,
        saidAmount: amount,
        saidCurrency: from.currency.code,
      ),
    );
  }

  @override
  Future<AiToolResult> commit(TransactionDraft draft) async {
    final transfer = draft.transaction;
    await _transactionService.insertTransaction(transfer);

    return AiToolResult.ok({
      'id': transfer.id,
      'fromAccountId': draft.account.id,
      'toAccountId': draft.receivingAccount!.id,
      'amount': transfer.value,
      'currency': draft.account.currency.code,
      'valueInDestiny': transfer.valueInDestiny,
      'currencyInDestiny': draft.receivingAccount!.currency.code,
      'date': transfer.date.toIso8601String(),
      'status': transfer.status?.name,
      'committed': true,
    });
  }
}
