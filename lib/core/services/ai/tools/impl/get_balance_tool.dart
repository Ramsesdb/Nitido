import 'package:collection/collection.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';

import '../ai_tool.dart';
import '../ai_tool_data.dart';

class GetBalanceTool implements AiTool {
  final AccountService _accountService;

  GetBalanceTool({AccountService? accountService})
    : _accountService = accountService ?? AccountService.instance;

  @override
  String get name => 'get_balance';

  @override
  String get description =>
      'Devuelve el saldo actual de una cuenta por id, o el saldo total de todas '
      'las cuentas cuando no se pasa accountId. balance esta en la divisa de la '
      'cuenta (currency); convertedBalance y total, en la moneda preferida.';

  @override
  bool get isMutating => false;

  @override
  Map<String, dynamic> get parametersSchema => {
    'type': 'object',
    'properties': {
      'accountId': {
        'type': 'string',
        'description':
            'ID de la cuenta a consultar. Omite el campo para sumar todas las cuentas.',
      },
      'convertToPreferredCurrency': {
        'type': 'boolean',
        'description':
            'Si true, agrega cada saldo convertido a la moneda preferida del '
            'usuario, y el total.',
        'default': true,
      },
    },
    'additionalProperties': false,
  };

  @override
  Future<AiToolResult> execute(Map<String, dynamic> args) async {
    final accountId = args['accountId'] as String?;
    final convert = (args['convertToPreferredCurrency'] as bool?) ?? true;

    final accounts = (await readAccountsForAi(_accountService)).visible;

    final rates = await ExchangeRateService.instance.watchRates().first;
    final preferredCurrency =
        appStateSettings[SettingKey.preferredCurrency] ??
        ExchangeRateTable.baseCurrency;

    /// `null` if the rate is unknown
    double? toPreferred(double balance, Account account) => rates.convert(
      balance,
      from: account.currency.code,
      to: preferredCurrency,
      source: appStateSettings[SettingKey.preferredRateSource],
    );

    Future<Map<String, dynamic>> entryOf(Account account) async {
      final balance = await _accountService
          .getAccountMoney(account: account)
          .first;

      return {
        'accountId': account.id,
        'name': account.name,
        'currency': account.currency.code,
        'balance': balance,
        if (convert) ...{
          'convertedBalance': toPreferred(balance, account),
          'convertedCurrency': preferredCurrency,
        },
      };
    }

    if (accountId != null) {
      final account = accounts.firstWhereOrNull((a) => a.id == accountId);

      return account == null
          ? AiToolResult.error(
              'Account not found: $accountId',
              code: 'account_not_found',
            )
          : AiToolResult.ok(await entryOf(account));
    }

    final entries = [for (final account in accounts) await entryOf(account)];

    return AiToolResult.ok({
      'accounts': entries,
      if (convert) ...{
        'total': entries
            .map((entry) => entry['convertedBalance'] as double? ?? 0)
            .sum,
        'totalCurrency': preferredCurrency,
        // Their accounts are not in the total
        'currenciesWithoutRate': {
          for (final entry in entries)
            if (entry['convertedBalance'] == null) entry['currency'],
        }.toList(),
      },
    });
  }
}
