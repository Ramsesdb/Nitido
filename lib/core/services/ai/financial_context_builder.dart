import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/services/ai/tools/ai_tool_data.dart';

/// Builds a small bootstrap summary for the assistant's system prompt. Lists
/// what the user HAS (account names + currencies, category names/ids) but NO
/// amounts and NO recent transactions — fresh figures come from AI tool calls
/// (`get_balance`, `list_transactions`, etc.).
///
/// Rationale: halves system-prompt tokens, eliminates staleness, steers the
/// model toward tool use rather than reasoning over baked-in snapshots.
class FinancialContextBuilder {
  static final instance = FinancialContextBuilder._();
  FinancialContextBuilder._();

  /// The model can only use the ids that it reads here, so every list has its
  /// own limit: a long one never leaves the others out.
  static const int _maxListChars = 3000;

  Future<String> buildContext() async {
    try {
      final accounts = (await readAccountsForAi()).visible;
      final categories = await CategoryService.instance.getCategories().first;

      return 'Responde SIEMPRE en espanol. Usa las tools disponibles para obtener '
          'saldos, transacciones, estadisticas y presupuestos — nunca inventes '
          'montos ni fechas. Si falta un dato, llama la tool correspondiente.\n\n'
          'Cuentas del usuario:\n${_list([for (final account in accounts)
            // The tools can not use the closed ones
            if (!account.isClosed) '${account.id}: ${account.name} (${account.currency.code}${account.type == AccountType.saving ? ', ahorro: solo transferencias' : ''})'])}\n\n'
          'Categorias de gasto:\n${_list([for (final category in categories)
            if (category.type.isExpense) '${category.id}: ${category.name}'])}\n\n'
          'Categorias de ingreso:\n${_list([for (final category in categories)
            if (category.type.isIncome) '${category.id}: ${category.name}'])}';
    } catch (_) {
      return 'Contexto financiero no disponible. Usa las tools para consultar datos.';
    }
  }

  static String _list(List<String> items) {
    if (items.isEmpty) return '- (ninguna)';

    final list = StringBuffer();
    for (final (index, item) in items.indexed) {
      if (list.length + item.length > _maxListChars) {
        list.write('\n(y ${items.length - index} mas)');
        break;
      }
      if (index > 0) list.write('\n');
      list.write('- $item');
    }

    return list.toString();
  }
}
