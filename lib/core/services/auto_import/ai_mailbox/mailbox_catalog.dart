import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_config.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_choices.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_share.dart';

/// The limits of the server.
const _maxAccounts = 200;
const _maxCategories = 500;
const _maxName = 100;

final _currencyCode = RegExp(r'^[A-Z]{3,5}$');

/// Cut to the longest name that the server takes, without breaking a character.
String _fit(String name) {
  if (name.length <= _maxName) return name;

  final fitted = StringBuffer();
  for (final character in name.characters) {
    if (fitted.length + character.length > _maxName) break;
    fitted.write(character);
  }
  return fitted.toString().trim();
}

/// What the mailbox tells the AI: only names, as the paste instructions call
/// them. The server refuses repeated names, so a later one is left out.
Map<String, Object> mailboxCatalog({
  required List<SharedAccount> accounts,
  required List<Category> categories,
}) {
  final accountsByName = <String, Map<String, Object>>{};
  for (final (:account, :name) in accounts) {
    final fitted = _fit(name);
    final currency = account.currency.code;
    if (fitted.isEmpty || !_currencyCode.hasMatch(currency)) continue;
    accountsByName.putIfAbsent(
      fitted,
      () => {'nombre': fitted, 'moneda': currency},
    );
  }

  final categoriesByName = <String, Map<String, Object>>{};
  for (final category in categories) {
    final name = _fit(shareableName(category.name));
    if (name.isEmpty) continue;

    final parent = category.parentCategory;
    final parentName = parent == null ? '' : _fit(shareableName(parent.name));
    final type = switch (category.type) {
      CategoryType.E => 'gasto',
      CategoryType.I => 'ingreso',
      CategoryType.B => 'ambos',
    };

    final saved = categoriesByName[name];
    if (saved == null) {
      categoriesByName[name] = {
        'nombre': name,
        'tipo': type,
        if (parentName.isNotEmpty) 'padre': parentName,
      };
    } else if (saved['tipo'] != type) {
      saved['tipo'] = 'ambos';
    }
  }

  return {
    'cuentas': [...accountsByName.values.take(_maxAccounts)],
    'categorias': [...categoriesByName.values.take(_maxCategories)],
  };
}

/// The catalog of what the user shared, as it is now. The server keeps it while
/// the app is locked, so the saving accounts are not in it while Hidden Mode is
/// on.
Future<Map<String, Object>> sharedMailboxCatalog(MailboxConfig config) async {
  final choices = await AiChoices.load();
  final isHiding = await HiddenModeService.instance.isEnabled();
  final accounts = await AccountService.instance.getAccounts().first;
  final categories = await CategoryService.instance.getCategories().first;
  final shared = config.sharedAccounts ?? const {};

  return mailboxCatalog(
    accounts: [
      for (final account in accounts)
        if (shared.contains(account.id) &&
            !choices.excludedAccounts.contains(account.id) &&
            !account.isClosed &&
            !(isHiding && account.type == AccountType.saving))
          (
            account: account,
            name: choices.nicknames[account.id] ?? shareableName(account.name),
          ),
    ],
    categories: [
      for (final category in categories)
        if (config.sharedCategories.contains(category.id) &&
            !AiChoices.isCategoryExcluded(choices.excludedCategories, category))
          category,
    ],
  );
}
