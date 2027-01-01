import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/accounts/account_selector.dart';
import 'package:nitido/app/transactions/auto_import/widgets/pending_import_tile.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/services/auto_import/review/p2p_order.dart';
import 'package:nitido/core/services/auto_import/review/p2p_union.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// What the money of [candidate] does: from one side to the other.
String _moneyOf(P2pCandidate candidate) {
  final coins = formatImportMoney(candidate.cryptoAmount, 'USD');
  final money = formatImportMoney(candidate.fiatAmount, candidate.details.fiat);
  return candidate.details.isSale ? '$coins → $money' : '$money → $coins';
}

/// The movements that the proposal being reviewed could be united with.
class P2pUnionCard extends StatelessWidget {
  const P2pUnionCard({
    super.key,
    required this.proposal,
    required this.candidates,
    required this.onUnite,
  });

  final PendingImportInDB proposal;
  final List<P2pCandidate> candidates;

  /// Null while something is being saved.
  final void Function(P2pCandidate candidate)? onUnite;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context).pending_imports.union;
    final isOrder = proposal.sender == kP2pSender;

    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: Text(t.title),
            subtitle: Text(t.help),
          ),
          for (final candidate in candidates)
            ListTile(
              dense: true,
              title: Text(_otherSide(t, candidate, isOrder: isOrder)),
              subtitle: Wrap(
                children: [
                  BlurBasedOnPrivateMode(child: Text(_moneyOf(candidate))),
                  Text(
                    [
                      '',
                      DateFormat(
                        'dd/MM HH:mm',
                      ).format(isOrder ? candidate.date : candidate.order.date),
                      _state(t, candidate, isOrder: isOrder),
                    ].join(' · '),
                  ),
                ],
              ),
              trailing: FilledButton.tonal(
                onPressed: onUnite == null ? null : () => onUnite!(candidate),
                child: Text(t.unite),
              ),
            ),
        ],
      ),
    );
  }

  String _otherSide(
    Translations$pending_imports$union$en t,
    P2pCandidate candidate, {
    required bool isOrder,
  }) {
    if (!isOrder) return candidate.details.isSale ? t.sale : t.purchase;

    final saved = candidate.saved;
    return saved?.type == TransactionType.transfer ? t.written : t.bank;
  }

  String _state(
    Translations$pending_imports$union$en t,
    P2pCandidate candidate, {
    required bool isOrder,
  }) {
    if (candidate.saved != null) return t.saved;
    final isDuplicate =
        isOrder &&
        candidate.bankProposal!.status ==
            TransactionProposalStatus.duplicate.dbValue;
    return isDuplicate ? t.duplicate : t.to_review;
  }
}

/// Asks to unite a candidate, and for the accounts that are not known. Pops the
/// accounts of the coins and of the bank money.
class UniteDialog extends StatefulWidget {
  const UniteDialog({
    super.key,
    required this.candidate,
    this.cryptoAccountId,
    this.bankAccountId,
  });

  final P2pCandidate candidate;
  final String? cryptoAccountId;
  final String? bankAccountId;

  @override
  State<UniteDialog> createState() => _UniteDialogState();
}

class _UniteDialogState extends State<UniteDialog> {
  late String? _crypto = widget.cryptoAccountId;
  late String? _bank = widget.bankAccountId;

  Future<String?> _pick(String currency) async {
    final result = await showAccountSelectorBottomSheet(
      context,
      AccountSelectorModal(
        allowMultiSelection: false,
        filterSavingAccounts: false,
        includeArchivedAccounts: false,
        currencyCode: currency,
      ),
    );
    return result == null || result.isEmpty ? null : result.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final texts = t.pending_imports.union;
    final candidate = widget.candidate;
    final isSale = candidate.details.isSale;
    final coins = formatImportMoney(candidate.cryptoAmount, 'USD');
    final money = formatImportMoney(
      candidate.fiatAmount,
      candidate.details.fiat,
    );

    return StreamBuilder<List<Account>>(
      stream: HiddenModeService.instance.visibleAccounts(),
      builder: (context, snapshot) {
        final names = {
          for (final account in snapshot.data ?? <Account>[])
            account.id: account.name,
        };
        final from = names[isSale ? _crypto : _bank];
        final to = names[isSale ? _bank : _crypto];

        Widget accountRow(
          String label,
          String? id,
          String currency,
          void Function(String id) onPicked,
        ) => ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          subtitle: Text(names[id] ?? t.account.select.one),
          trailing: const Icon(Icons.arrow_drop_down),
          onTap: () async {
            final picked = await _pick(currency);
            if (picked != null && mounted) setState(() => onPicked(picked));
          },
        );

        return AlertDialog(
          title: Text(texts.confirm_title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                accountRow(
                  texts.coins_account,
                  _crypto,
                  'USD',
                  (id) => _crypto = id,
                ),
                accountRow(
                  texts.bank_account,
                  _bank,
                  candidate.details.fiat,
                  (id) => _bank = id,
                ),
                if (from != null && to != null)
                  BlurBasedOnPrivateMode(
                    child: Text(
                      texts.confirm_result(
                        from: from,
                        to: to,
                        sent: isSale ? coins : money,
                        received: isSale ? money : coins,
                      ),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                if (candidate.saved != null) ...[
                  const SizedBox(height: 8),
                  Text(texts.confirm_saved),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.ui_actions.cancel),
            ),
            FilledButton(
              onPressed: from == null || to == null || _crypto == _bank
                  ? null
                  : () => Navigator.pop(context, (
                      crypto: _crypto!,
                      bank: _bank!,
                    )),
              child: Text(texts.unite),
            ),
          ],
        );
      },
    );
  }
}
