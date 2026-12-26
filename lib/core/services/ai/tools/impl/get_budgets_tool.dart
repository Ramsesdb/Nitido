import 'dart:math';

import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/database/services/budget/budget_service.dart';
import 'package:nitido/core/presentation/widgets/targets/visible_targets.dart';

import '../ai_tool.dart';

class GetBudgetsTool implements AiTool {
  final BudgetServive _budgetService;

  GetBudgetsTool({BudgetServive? budgetService})
    : _budgetService = budgetService ?? BudgetServive.instance;

  @override
  String get name => 'get_budgets';

  @override
  String get description =>
      'Lista los presupuestos del usuario con su limite, valor consumido y '
      'porcentaje usado, en la moneda currency. Por defecto solo los activos.';

  @override
  bool get isMutating => false;

  @override
  Map<String, dynamic> get parametersSchema => {
    'type': 'object',
    'properties': {
      'includeInactive': {
        'type': 'boolean',
        'description':
            'Si true, incluye presupuestos pasados o futuros. Default false.',
        'default': false,
      },
    },
    'additionalProperties': false,
  };

  @override
  Future<AiToolResult> execute(Map<String, dynamic> args) async {
    final includeInactive = (args['includeInactive'] as bool?) ?? false;

    // The ones that the screens hide must not reach the model either
    final budgets = await watchVisibleTargets(
      _budgetService.getBudgets(),
    ).first;
    final filtered = includeInactive
        ? budgets
        : budgets.where((b) => b.isActive).toList();

    final now = DateTime.now();

    final items = <Map<String, dynamic>>[];
    for (final budget in filtered) {
      final range = budget.currentDateRange;
      final balance = await TransactionService.instance
          .getTransactionsCountAndBalanceWithMissing(
            filters: budget.trFilters.copyWith(
              maxDate: now.isBefore(range.end) ? now : range.end,
            ),
          )
          .first;
      final used = max(0.0, -balance.valueSum);
      items.add({
        'id': budget.id,
        'name': budget.name,
        'limit': budget.limitAmount,
        'used': used,
        'remaining': budget.limitAmount - used,
        'percentUsed': budget.limitAmount == 0
            ? 0.0
            : (used / budget.limitAmount) * 100,
        'fromDate': range.start.toIso8601String(),
        'toDate': range.end.toIso8601String(),
        'isActive': budget.isActive,
        'currency':
            appStateSettings[SettingKey.preferredCurrency] ??
            ExchangeRateTable.baseCurrency,
        // Their transactions are not in 'used'
        'currenciesWithoutRate': balance.missingRateCurrencies.toList(),
      });
    }

    return AiToolResult.ok({'count': items.length, 'budgets': items});
  }
}
