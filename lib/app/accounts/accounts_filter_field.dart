import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/accounts/account_selector.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/extensions/lists.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/presentation/widgets/count_indicator.dart';
import 'package:nitido/core/presentation/widgets/form_fields/list_tile_field.dart';
import 'package:nitido/i18n/generated/translations.g.dart';
import 'package:rxdart/rxdart.dart';

/// Lets the user choose the accounts that a filter takes into account, as in the
/// ones of the transactions, the budgets and the goals.
class AccountsFilterField extends StatelessWidget {
  const AccountsFilterField({
    super.key,
    required this.accountsIDs,
    required this.onChanged,
    this.icon = Icons.account_balance_rounded,
  });

  /// `null` if all the accounts are selected
  final Iterable<String>? accountsIDs;

  final ValueChanged<List<String>?> onChanged;
  final IconData icon;

  Future<void> _select(BuildContext context, List<Account> accounts) async {
    final isHidden = HiddenModeService.instance.isHidden;
    final ids = accountsIDs;

    // The hidden accounts can not be unselected, so they are only there if the
    // user chose them before.
    final initial = accounts
        .where((e) => ids == null ? !isHidden(e) : ids.contains(e.id))
        .toList();

    final selection = await showAccountSelectorBottomSheet(
      context,
      AccountSelectorModal(
        allowMultiSelection: true,
        filterSavingAccounts: false,
        selectedAccounts: initial,
      ),
    );
    if (selection == null) return;

    final selectedIds = selection.map((e) => e.id).toList();

    if (ids != null) {
      return onChanged(
        selectedIds.length == accounts.length ? null : selectedIds,
      );
    }

    if (initial.every((e) => selectedIds.contains(e.id))) {
      return onChanged(null);
    }

    // The app may have been locked with the selector open
    final visibleIds = selection.whereNot(isHidden).map((e) => e.id).toList();
    if (visibleIds.isNotEmpty) onChanged(visibleIds);
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return StreamBuilder(
      stream: HiddenModeService.instance.isLockedStream.switchMap(
        (_) => AccountService.instance.getAccounts(),
      ),
      builder: (context, snapshot) {
        final accounts = snapshot.data ?? const <Account>[];
        final selected = accounts
            .where((e) => accountsIDs?.contains(e.id) ?? true)
            .toList();
        final hidden = selected
            .where(HiddenModeService.instance.isHidden)
            .length;

        return ListTileField(
          title: t.general.accounts,
          leading: Icon(icon),
          trailing: CountIndicatorWithExpandArrow(
            countToDisplay: accountsIDs == null ? null : selected.length,
          ),
          subtitle: accountsIDs == null
              ? t.account.select.all
              : [
                  ...selected
                      .whereNot(HiddenModeService.instance.isHidden)
                      .map((e) => e.name),
                  if (hidden > 0)
                    t.settings.hidden_mode.hidden_accounts(n: hidden),
                ].printFormatted(),
          onTap: snapshot.hasData ? () => _select(context, accounts) : null,
        );
      },
    );
  }
}
