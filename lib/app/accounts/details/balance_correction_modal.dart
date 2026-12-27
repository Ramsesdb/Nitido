import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:nitido/app/settings/widgets/pin_modal.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/bottom_sheet_footer.dart';
import 'package:nitido/core/presentation/widgets/inline_info_card.dart';
import 'package:nitido/core/presentation/widgets/modal_container.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/title_and_amount.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/services/auto_import/binance/binance_balance.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';
import 'package:nitido/core/utils/text_field_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Whether the user can write the balance of [account]: an open one, and not
/// the one that older versions made up, which is not synchronized.
bool canCorrectBalance(Account account) =>
    !account.isClosed &&
    !isPlaceholder('accounts', {
      'name': account.name,
      'iconId': account.iconId,
      'currencyId': account.currency.code,
      'iniValue': account.iniValue,
    });

Future<void> showBalanceCorrectionModal(
  BuildContext context,
  Account account,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => BalanceCorrectionModal(account: account),
);

/// The user writes the balance that the account really has now.
class BalanceCorrectionModal extends StatefulWidget {
  const BalanceCorrectionModal({super.key, required this.account});

  final Account account;

  @override
  State<BalanceCorrectionModal> createState() => _BalanceCorrectionModalState();
}

class _BalanceCorrectionModalState extends State<BalanceCorrectionModal> {
  final _controller = TextEditingController();

  late final Stream<double> _balance = AccountService.instance.getAccountMoney(
    account: widget.account,
  );
  late final Future<int> _pending = _countPending();
  late final Future<bool> _isFollowedByBinance = _readIsFollowedByBinance();

  var _isSaving = false;

  /// The movements of the account that are waiting for the user.
  Future<int> _countPending() async {
    final db = AppDB.instance;
    final id = widget.account.id;
    final captured =
        await (db.select(db.pendingImports)..where(
              (p) =>
                  p.status.isIn([
                    TransactionProposalStatus.pending.dbValue,
                    TransactionProposalStatus.duplicate.dbValue,
                  ]) &
                  (p.accountId.equals(id) | p.receivingAccountId.equals(id)),
            ))
            .get();
    final scheduled = await TransactionService.instance
        .countTransactions(
          filters: TransactionFilterSet(
            accountsIDs: [id],
            status: [TransactionStatus.pending],
            maxDate: DateTime.now(),
          ),
        )
        .first;

    return captured.length + scheduled;
  }

  Future<bool> _readIsFollowedByBinance() async =>
      await CaptureOrchestrator.instance.isReadingBinance &&
      await BinanceBalance(AppDB.instance).follows(widget.account.id);

  Future<void> _save(double balance) async {
    // It can be locked with this sheet open
    if (HiddenModeService.instance.isHidden(widget.account)) return;
    setState(() => _isSaving = true);

    final t = Translations.of(context);
    try {
      final correction = await BalanceCorrectionService.instance.add(
        widget.account.id,
        balance,
      );
      if (mounted) Navigator.of(context).pop();

      NitidoSnackbar.success(
        SnackbarParams(
          t.account.balance_correction.saved,
          duration: const Duration(seconds: 8),
          actions: [
            NitidoSnackbarAction(
              label: t.ui_actions.undo,
              onPressed: () =>
                  BalanceCorrectionService.instance.delete(correction.id),
            ),
          ],
        ),
      );
    } catch (e) {
      NitidoSnackbar.error(SnackbarParams.fromError(e));
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _updateFromBinance() async {
    setState(() => _isSaving = true);

    final t = Translations.of(context).account.balance_correction;
    final isDone = await CaptureOrchestrator.instance.adjustBinanceBalance();
    if (mounted) Navigator.of(context).pop();

    isDone
        ? NitidoSnackbar.success(SnackbarParams(t.binance_done))
        : NitidoSnackbar.error(SnackbarParams(t.binance_failed));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  // Above the rest, to listen to it only once
  Widget build(BuildContext context) => StreamBuilder(
    stream: _balance,
    builder: (context, balance) => StreamBuilder(
      stream: HiddenModeService.instance.isLockedStream,
      builder: (context, _) {
        final t = Translations.of(context);

        // It can be locked with this sheet open: nothing of it is shown
        if (HiddenModeService.instance.isHidden(widget.account)) {
          return ModalContainer(
            title: t.account.balance_correction.title,
            bodyPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            body: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(t.settings.hidden_mode.hidden_account),
                const SizedBox(height: 16),
                FilledButton.icon(
                  icon: const Icon(Icons.lock_open_rounded),
                  label: Text(t.settings.hidden_mode.pin.unlock_title),
                  onPressed: () => showUnlockPinModal(context),
                ),
              ],
            ),
          );
        }

        return FutureBuilder(
          future: _isFollowedByBinance,
          builder: (context, snapshot) => switch (snapshot.data) {
            null => const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            ),
            true => _buildContent(
              context,
              balance: balance.data,
              body: [Text(t.account.balance_correction.followed)],
              footer: BottomSheetFooter(
                submitText: t.account.balance_correction.update_from_binance,
                submitIcon: Icons.sync,
                onSaved: _isSaving ? null : _updateFromBinance,
              ),
            ),
            false => _buildForm(context, balance.data),
          },
        );
      },
    ),
  );

  Widget _buildContent(
    BuildContext context, {
    required double? balance,
    required List<Widget> body,
    required Widget footer,
  }) => ModalContainer(
    title: Translations.of(context).account.balance_correction.title,
    subtitle: widget.account.name,
    bodyPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    footer: footer,
    body: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AmountRow(
            label: Translations.of(
              context,
            ).account.balance_correction.app_balance,
            amount: balance,
            account: widget.account,
          ),
          const SizedBox(height: 16),
          ...body,
        ],
      ),
    ),
  );

  Widget _buildForm(BuildContext context, double? balance) {
    final texts = Translations.of(context).account.balance_correction;
    final decimalPlaces = widget.account.currency.decimalPlaces;
    final text = _controller.text.trim();
    final value = parseTypedAmount(
      text,
      decimalPlaces: decimalPlaces,
      allowNegative: true,
    );

    return _buildContent(
      context,
      balance: balance,
      footer: BottomSheetFooter(
        onSaved: value == null || _isSaving ? null : () => _save(value),
      ),
      body: [
        TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          decoration: InputDecoration(
            labelText: texts.real_balance,
            suffixText: widget.account.currency.symbol,
            // Why it is not taken, without the sign
            errorText: value != null
                ? null
                : amountValidator(
                    text.replaceFirst(RegExp('^[-−]'), ''),
                    decimalPlaces: decimalPlaces,
                  ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (value != null) ...[
          const SizedBox(height: 12),
          // The number that was understood
          _AmountRow(
            label: texts.real_balance,
            amount: value,
            account: widget.account,
            followPrivateMode: false,
          ),
          _AmountRow(
            label: texts.difference,
            amount: balance == null ? null : value - balance,
            account: widget.account,
          ),
        ],
        const SizedBox(height: 16),
        FutureBuilder(
          future: _pending,
          builder: (context, snapshot) => InlineInfoCard(
            mode: InlineInfoCardMode.info,
            text: [
              texts.info,
              if ((snapshot.data ?? 0) > 0) texts.pending(n: snapshot.data!),
            ].join(' '),
          ),
        ),
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    required this.account,
    this.followPrivateMode = true,
  });

  final String label;

  /// Nothing until it is read.
  final double? amount;
  final Account account;
  final bool followPrivateMode;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: amount == null
        ? Text(label)
        // A big amount goes below its label
        : TitleAndAmount(
            spacing: 12,
            crossAxisAlignment: CrossAxisAlignment.center,
            title: Text(label),
            amount: CurrencyDisplayer(
              amountToConvert: amount!,
              currency: account.currency,
              followPrivateMode: followPrivateMode,
              integerStyle: Theme.of(context).textTheme.titleMedium!,
            ),
          ),
  );
}
