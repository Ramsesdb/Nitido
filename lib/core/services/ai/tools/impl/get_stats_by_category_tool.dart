import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/ai/category_stats.dart';

import '../ai_tool.dart';
import '../ai_tool_data.dart';

class GetStatsByCategoryTool implements AiTool {
  final TransactionService _transactionService;

  GetStatsByCategoryTool({TransactionService? transactionService})
    : _transactionService = transactionService ?? TransactionService.instance;

  @override
  String get name => 'get_stats_by_category';

  @override
  String get description =>
      'Agrega el gasto o ingreso por categoria en un periodo. Devuelve total '
      'por categoria y total global, convertido a la moneda preferida del usuario.';

  @override
  bool get isMutating => false;

  @override
  Map<String, dynamic> get parametersSchema => {
    'type': 'object',
    'properties': {
      'fromDate': {
        'type': 'string',
        'description': 'Fecha inicial inclusiva (ISO 8601 YYYY-MM-DD).',
      },
      'toDate': {
        'type': 'string',
        'description': 'Fecha final inclusiva (ISO 8601 YYYY-MM-DD).',
      },
      'type': {
        'type': 'string',
        'enum': ['expense', 'income'],
        'description': 'Tipo de transaccion a agregar (default expense).',
        'default': 'expense',
      },
    },
    'required': ['fromDate', 'toDate'],
    'additionalProperties': false,
  };

  @override
  Future<AiToolResult> execute(Map<String, dynamic> args) async {
    final fromDate = parseAiDate(args['fromDate']);
    final toDate = parseAiPeriodEnd(args['toDate']);
    if (fromDate == null || toDate == null) {
      return AiToolResult.error(
        'Invalid or missing date. Use ISO 8601 YYYY-MM-DD for fromDate and toDate.',
        code: 'invalid_date',
      );
    }

    final typeArg = (args['type'] as String?) ?? 'expense';
    final txType = typeArg == 'income'
        ? TransactionType.income
        : TransactionType.expense;

    final stats = await getStatsByCategory(
      from: fromDate,
      to: toDate,
      type: txType,
      transactionService: _transactionService,
    );

    return AiToolResult.ok({
      'fromDate': fromDate.toIso8601String(),
      // Exclusive
      'toDate': toDate.toIso8601String(),
      'type': typeArg == 'income' ? 'income' : 'expense',
      'currency':
          appStateSettings[SettingKey.preferredCurrency] ??
          ExchangeRateTable.baseCurrency,
      'total': stats.total,
      'categories': [
        for (final (:category, :amount) in stats.categories)
          {
            'categoryId': category.id,
            'categoryName': category.name,
            'amount': amount,
          },
      ],
      // Their transactions are not in the total
      'currenciesWithoutRate': stats.currenciesWithoutRate.toList(),
    });
  }
}
