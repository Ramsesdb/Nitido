import 'package:flutter/material.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:rxdart/rxdart.dart';

/// The money of an [account] and how it has changed between [startDate] and
/// [endDate], for the accounts of the dashboard. The [builder] receives the
/// same streams until something that changes them does.
class AccountBalanceBuilder extends StatefulWidget {
  const AccountBalanceBuilder({
    super.key,
    required this.account,
    required this.startDate,
    required this.endDate,
    required this.refreshTick,
    required this.builder,
  });

  final Account account;
  final DateTime? startDate;
  final DateTime? endDate;

  /// The balances are read again when it changes.
  final int refreshTick;

  final Widget Function(
    BuildContext context,
    Stream<double> balance,
    Stream<double> variation,
  )
  builder;

  @override
  State<AccountBalanceBuilder> createState() => _AccountBalanceBuilderState();
}

class _AccountBalanceBuilderState extends State<AccountBalanceBuilder> {
  late Stream<double> _balance = _getBalance();
  late Stream<double> _variation = _getVariation();

  Stream<double> _getBalance() =>
      // Shown in several places, like with its equivalent
      AccountService.instance
          .getAccountMoney(account: widget.account)
          .shareValue();

  Stream<double> _getVariation() =>
      AccountService.instance.getAccountsMoneyVariation(
        accounts: [widget.account],
        startDate: widget.startDate,
        endDate: widget.endDate,
        convertToPreferredCurrency: false,
      );

  @override
  void didUpdateWidget(AccountBalanceBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);

    final accountChanged =
        oldWidget.refreshTick != widget.refreshTick ||
        oldWidget.account.currencyId != widget.account.currencyId ||
        oldWidget.account.date != widget.account.date;

    if (accountChanged) _balance = _getBalance();

    if (accountChanged ||
        oldWidget.startDate != widget.startDate ||
        oldWidget.endDate != widget.endDate) {
      _variation = _getVariation();
    }
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _balance, _variation);
}
