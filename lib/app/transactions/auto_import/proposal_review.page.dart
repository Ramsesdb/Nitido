import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/accounts/account_selector.dart';
import 'package:nitido/app/categories/selectors/category_picker.dart';
import 'package:nitido/app/transactions/auto_import/widgets/p2p_union_card.dart';
import 'package:nitido/app/transactions/auto_import/widgets/proposal_origin_chip.dart';
import 'package:nitido/app/transactions/auto_import/widgets/proposal_status_chip.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/constants/fallback_categories.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/corrected_balance_notice.dart';
import 'package:nitido/core/services/auto_import/review/captured_currency.dart';
import 'package:nitido/core/services/auto_import/review/imported_transaction.dart';
import 'package:nitido/core/services/auto_import/review/learned_choices.dart';
import 'package:nitido/core/services/auto_import/review/p2p_order.dart';
import 'package:nitido/core/services/auto_import/review/p2p_union.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/core/utils/text_field_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Review page for a single pending import proposal.
///
/// Pre-fills a form with the captured data and allows the user to
/// edit, confirm (creating a real transaction), reject, or postpone.
class ProposalReviewPage extends StatefulWidget {
  const ProposalReviewPage({super.key, required this.pendingImport});

  final PendingImportInDB pendingImport;

  @override
  State<ProposalReviewPage> createState() => _ProposalReviewPageState();
}

class _ProposalReviewPageState extends State<ProposalReviewPage> {
  final _formKey = GlobalKey<FormState>();

  late TransactionType _type;
  late TextEditingController _amountController;
  late TextEditingController _counterpartyController;
  late TextEditingController _notesController;
  late String _currencyId;
  late DateTime _date;
  Account? _selectedAccount;
  Category? _selectedCategory;
  bool _categoryIsAiSuggested = false;
  bool _isSaving = false;
  Account? _selectedTransferAccount;
  late TextEditingController _valueInDestinyController;

  /// What was captured, when it is what a transfer brought: the amount that was
  /// paid for it does not change it.
  ({String amount, String currency})? _received;

  /// The account that an AI named, to tell why it is not selected.
  Account? _namedByAi;

  /// The currency of what the AI said arrives of a transfer: the one of the
  /// account that it named or, if the app does not have it, of the amount.
  late String? _arrivesIn = widget.pendingImport.receivingAccountId == null
      ? capturedCurrency(widget.pendingImport.currencyId)
      : null;

  /// What was proposed from what the user did before with the same payee.
  bool _isCategoryLearned = false;
  bool _isAccountLearned = false;

  /// What this movement could be united with, loaded once.
  List<P2pCandidate> _unions = const [];
  late final Future<void> _unionsLoaded;

  @override
  void initState() {
    super.initState();
    final pi = widget.pendingImport;

    _type = pi.type == 'T'
        ? TransactionType.transfer
        : pi.type == 'I'
        ? TransactionType.income
        : TransactionType.expense;
    _amountController = TextEditingController(text: _formatAmount(pi.amount));
    _counterpartyController = TextEditingController(
      text: pi.counterpartyName ?? '',
    );
    // There are no accounts in USDT: its movements are saved as dollars
    _currencyId = capturedCurrency(pi.currencyId);
    _date = pi.date;

    _valueInDestinyController = TextEditingController(
      text: pi.valueInDestiny == null ? '' : _formatAmount(pi.valueInDestiny!),
    );
    if (_type == TransactionType.transfer && pi.receivingAccountId != null) {
      _resolveTransferAccount(pi.receivingAccountId!);
    }

    _notesController = TextEditingController(text: importNotes(pi));

    _prefill();
    _unionsLoaded = _loadUnions();
  }

  /// The amounts that the app wrote in the fields. Left untouched, they are
  /// saved exactly, with all their decimals.
  final _written = <String, double>{};

  String _formatAmount(double amount) {
    final text = formatImportAmount(amount);
    _written[text] = amount;
    return text;
  }

  /// The amount of [text], in the currency of [account].
  double? _readAmount(String text, Account? account) =>
      _written[text] ??
      parseTypedAmount(
        text,
        decimalPlaces: account?.currency.decimalPlaces ?? 2,
      );

  String? _amountError(String? value, Account? account) {
    if (value == null || value.isEmpty) return 'Requerido';
    final amount = _readAmount(value, account);
    if (amount == null) {
      return amountValidator(
        value,
        decimalPlaces: account?.currency.decimalPlaces ?? 2,
      );
    }
    return amount > 0 ? null : 'Monto invalido';
  }

  /// What Binance sent, or nothing for the rest of the channels.
  late final Map<String, dynamic> _binanceItem = binanceItemOf(
    widget.pendingImport,
  );

  late final P2pOrder? _p2pOrder = P2pOrder.tryParse(
    widget.pendingImport.rawText,
  );

  /// The other side of a P2P order: what was paid or received for the coins.
  ({double amount, String currency})? get _p2pPrice {
    final price = double.tryParse('${_binanceItem['totalPrice']}') ?? 0;
    final fiat = _binanceItem['fiat'];
    return price > 0 && fiat is String ? (amount: price, currency: fiat) : null;
  }

  /// What arrives of a P2P order that was proposed as a transfer.
  ({String amount, String currency})? get _p2pIncoming {
    final order = _p2pOrder;
    if (order == null || widget.pendingImport.type != 'T') return null;
    if (order.isSale) {
      return (amount: _formatAmount(order.total), currency: order.fiat);
    }
    return order.isDollar
        ? (amount: _formatAmount(order.cryptoAmount), currency: 'USD')
        : null;
  }

  /// Null too if the Hidden Mode is not showing it now: it is not filled in.
  Future<Account?> _findAccount(String id) async =>
      (await AccountService.instance.getAccounts().first)
          .where((a) => a.id == id && !HiddenModeService.instance.isHidden(a))
          .firstOrNull;

  Future<void> _resolveAccount(String accountId) async {
    final account = await _findAccount(accountId);
    // The amount of a movement is saved in the currency of its account
    if (account != null &&
        account.currency.code == _currencyId &&
        mounted &&
        _selectedAccount == null) {
      setState(() => _selectedAccount = account);
    }
  }

  bool get _isFromAi =>
      widget.pendingImport.channel == CaptureChannel.ai.dbValue;

  bool get _isReviewable {
    final status = widget.pendingImport.status;
    return status == TransactionProposalStatus.pending.dbValue ||
        status == TransactionProposalStatus.duplicate.dbValue;
  }

  /// The account and the category that the user chose the last times for the
  /// same payee, or the ones that the capture proposed.
  Future<void> _prefill() async {
    final pi = widget.pendingImport;
    // What was already decided is shown as it was captured
    final choice = !_isReviewable || pi.counterpartyName == null
        ? null
        : (await LearnedChoices.instance.load()).forPending(pi);
    if (!mounted) return;

    if (_isFromAi && _isReviewable) {
      if (pi.accountId case final accountId?) {
        final named = await _findAccount(accountId);
        if (!mounted) return;
        setState(() => _namedByAi = named);
      }
    }

    if (choice?.accountId ?? pi.accountId case final accountId?) {
      await _resolveAccount(accountId);
      if (!mounted) return;
      _isAccountLearned =
          choice?.accountId != null &&
          _selectedAccount?.id == choice?.accountId &&
          choice?.accountId != pi.accountId;
    }

    if (choice?.categoryId case final categoryId?) {
      final category = await CategoryService.instance
          .getCategoryById(categoryId)
          .first;
      if (!mounted) return;
      if (category != null && _selectedCategory == null) {
        setState(() {
          _selectedCategory = category;
          _isCategoryLearned = true;
        });
        return;
      }
    }

    if (_isAccountLearned) setState(() {});
    await _resolveInitialCategorySuggestion();
  }

  Future<void> _forgetLearned() async {
    final pi = widget.pendingImport;
    final texts = t.pending_imports;
    await LearnedChoices.instance.forget(_type, pi.counterpartyName!);
    if (!mounted) return;

    final hadCategory = _isCategoryLearned;
    final hadAccount = _isAccountLearned;
    setState(() {
      if (hadCategory) _selectedCategory = null;
      if (hadAccount) _selectedAccount = null;
      _isCategoryLearned = _isAccountLearned = false;
    });
    if (hadAccount) {
      if (pi.accountId case final accountId?) await _resolveAccount(accountId);
    }
    if (hadCategory) await _resolveInitialCategorySuggestion();
    if (mounted) _showMessage(texts.forgotten);
  }

  /// Only an offer: the movement can be saved even if it could not be looked for.
  Future<void> _loadUnions() async {
    try {
      final unions = await P2pUnion.instance.candidatesFor(
        widget.pendingImport,
      );
      if (mounted && unions.isNotEmpty) setState(() => _unions = unions);
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Auto-import: looking for unions');
    }
  }

  Future<void> _resolveTransferAccount(String accountId) async {
    final account = await _findAccount(accountId);
    if (account != null && mounted) {
      setState(() => _setTransferAccount(account));
    }
  }

  void _setTransferAccount(Account account) {
    _selectedTransferAccount = account;

    final pi = widget.pendingImport;
    final currency = account.currency.code;
    if (pi.type == TransactionType.transfer.databaseValue &&
        pi.valueInDestiny != null) {
      final isNamed = pi.receivingAccountId == account.id;
      if (isNamed) _arrivesIn = currency;
      // What the AI said arrives is of any account in that currency
      if (_isFromAi && currency == _arrivesIn) {
        _valueInDestinyController.text = _formatAmount(pi.valueInDestiny!);
        return;
      }
      if (isNamed) return;
    }

    final order = _p2pOrder;
    _valueInDestinyController.text = switch (_p2pPrice) {
      // What arrived is not what was sent: only the user knows it
      _ when isAiReceivedUnclear(pi) => '',
      _ when _received?.currency == currency => _received!.amount,
      _ when currency == _currencyId => _amountController.text,
      final price? when price.currency == currency => _formatAmount(
        price.amount,
      ),
      // The coins of a purchase
      _
          when order != null &&
              !order.isSale &&
              order.isDollar &&
              currency == 'USD' =>
        _formatAmount(order.cryptoAmount),
      // Only the user knows it
      _ => '',
    };
  }

  void _setType(TransactionType type) {
    final previousType = _type;
    if (type == previousType) return;
    _type = type;

    // A category of the other type is not kept
    if (type != TransactionType.transfer &&
        !(_selectedCategory?.type.matchWithTransactionType(type) ?? true)) {
      _selectedCategory = null;
      _categoryIsAiSuggested = _isCategoryLearned = false;
    }

    if (type == TransactionType.transfer &&
        previousType == TransactionType.income) {
      // What was captured is what arrived
      _received = (amount: _amountController.text, currency: _currencyId);
      _selectedTransferAccount = _selectedAccount;
      _selectedAccount = null;
      _valueInDestinyController.text = _amountController.text;

      final price = _p2pPrice;
      if (price != null) {
        _amountController.text = _formatAmount(price.amount);
        _currencyId = price.currency;
      }
      return;
    }

    final received = _received;
    _received = null;
    if (type != TransactionType.income ||
        previousType != TransactionType.transfer) {
      return;
    }

    if (_selectedTransferAccount == null) {
      final incoming = received ?? _p2pIncoming;
      if (incoming == null) return;
      _selectedAccount = null;
      _amountController.text = incoming.amount;
      _currencyId = incoming.currency;
    } else {
      _selectedAccount = _selectedTransferAccount;
      _selectedTransferAccount = null;
      _amountController.text = _valueInDestinyController.text;
      _currencyId = _selectedAccount!.currency.code;
    }
  }

  void _setCurrency(String currency) {
    // The bank texts can confuse dollars and bolivars. In any other case (e.g.
    // BTC, or what Binance tells) the amount is never the same number.
    const confused = {'USD', 'VES'};
    final isSameNumber =
        widget.pendingImport.channel != CaptureChannel.api.dbValue &&
        // What was paid in bolivars is often told in dollars to an AI
        !_isFromAi &&
        _received == null &&
        confused.contains(_currencyId) &&
        confused.contains(currency);

    if (!isSameNumber) _amountController.text = _knownAmount(currency);

    _currencyId = currency;
    if (_selectedAccount?.currency.code != currency) _selectedAccount = null;
    if (_selectedTransferAccount case final account? when _received == null) {
      _setTransferAccount(account);
    }
  }

  /// What was captured in that currency, or nothing if only the user knows it.
  String _knownAmount(String currency) {
    final pi = widget.pendingImport;
    final captured = capturedCurrency(pi.currencyId);

    return switch (_p2pPrice) {
      final price? when price.currency == currency => _formatAmount(
        price.amount,
      ),
      _ when currency == captured && _received == null => _formatAmount(
        pi.amount,
      ),
      _ => '',
    };
  }

  Future<void> _resolveInitialCategorySuggestion() async {
    final pi = widget.pendingImport;

    if (pi.proposedCategoryId != null) {
      final proposed = await CategoryService.instance
          .getCategoryById(pi.proposedCategoryId!)
          .first;
      if (proposed != null && mounted) {
        setState(() {
          _selectedCategory = proposed;
          _categoryIsAiSuggested = true;
        });
      }
      return;
    }

    final raw = pi.rawText.toLowerCase();
    final sender = (pi.sender ?? '').toLowerCase();
    final counterparty = (pi.counterpartyName ?? '').toLowerCase();
    final looksLikeBinanceTransfer =
        raw.contains('binance') ||
        sender.contains('binance') ||
        counterparty.contains('binance');

    // The text of an AI is not the one of a bank
    if (_isFromAi ||
        _type != TransactionType.expense ||
        !looksLikeBinanceTransfer) {
      return;
    }

    final savings = (await CategoryService.instance.getCategories().first)
        .where(
          (c) =>
              c.type.matchWithTransactionType(TransactionType.expense) &&
              c.name.toLowerCase().contains('ahorro'),
        )
        .firstOrNull;

    if (savings != null && mounted) {
      setState(() => _selectedCategory = savings);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _counterpartyController.dispose();
    _notesController.dispose();
    _valueInDestinyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pi = widget.pendingImport;
    final status = TransactionProposalStatus.fromDbValue(pi.status);
    final isDuplicate = status == TransactionProposalStatus.duplicate;
    final isReviewable = _isReviewable;

    return Scaffold(
      appBar: AppBar(title: const Text('Revisar propuesta')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Duplicate warning banner
            if (isDuplicate)
              Card(
                color: Colors.amber.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.amber.shade800,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Posible duplicado -- puede que ya hayas registrado '
                          'esta operacion manualmente. Revisa y decide.',
                          style: TextStyle(
                            color: Colors.amber.shade900,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (isDuplicate) const SizedBox(height: 12),

            // Origin chip + status chip
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ProposalOriginChip(channel: pi.channel, sender: pi.sender),
                ProposalStatusChip(status: status),
              ],
            ),
            const SizedBox(height: 20),

            if (_namedByAi case final named?
                when _selectedAccount == null &&
                    named.currency.code != _currencyId) ...[
              Text(
                Translations.of(context).ai_paste.currency_mismatch(
                  account: named.name,
                  currency: named.currency.code,
                  amountCurrency: _currencyId,
                ),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 20),
            ],

            if (isReviewable && _unions.isNotEmpty) ...[
              P2pUnionCard(
                proposal: pi,
                candidates: _unions,
                onUnite: _isSaving ? null : _unite,
              ),
              const SizedBox(height: 20),
            ],

            // Account selector
            Text(
              'Cuenta origen *',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: isReviewable ? _selectAccount : null,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  suffixIcon: isReviewable
                      ? const Icon(Icons.arrow_drop_down)
                      : null,
                ),
                child: Text(
                  _selectedAccount?.name ?? 'Seleccionar cuenta',
                  style: TextStyle(
                    color: _selectedAccount != null
                        ? null
                        : Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Type toggle. The words get smaller instead of breaking
            Text(
              'Tipo de transaccion',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.income,
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Ingreso', softWrap: false),
                  ),
                  icon: Icon(Icons.south_east_rounded),
                ),
                ButtonSegment(
                  value: TransactionType.expense,
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Gasto', softWrap: false),
                  ),
                  icon: Icon(Icons.north_east_rounded),
                ),
                ButtonSegment(
                  value: TransactionType.transfer,
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Transfer.', softWrap: false),
                  ),
                  icon: Icon(Icons.swap_horiz),
                ),
              ],
              selected: {_type},
              onSelectionChanged: isReviewable
                  ? (selected) => setState(() => _setType(selected.first))
                  : null,
            ),
            const SizedBox(height: 16),

            // Amount + currency
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _amountController,
                    readOnly: !isReviewable,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Monto',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => _amountError(value, _selectedAccount),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  // With big texts the code of the currency needs more
                  width: MediaQuery.textScalerOf(
                    context,
                  ).scale(110).clamp(110, 122),
                  child: DropdownButtonFormField<String>(
                    // ignore: deprecated_member_use
                    value: _currencyId,
                    isExpanded: true,
                    items: [
                      for (final currency in {
                        'VES',
                        'USD',
                        widget.pendingImport.currencyId,
                        _currencyId,
                      })
                        if (currency != 'USDT')
                          DropdownMenuItem(
                            value: currency,
                            child: Text(currency),
                          ),
                    ],
                    onChanged: isReviewable
                        ? (v) {
                            if (v != null && v != _currencyId) {
                              setState(() => _setCurrency(v));
                            }
                          }
                        : null,
                    decoration: const InputDecoration(
                      labelText: 'Moneda',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Date + time picker
            Text('Fecha y hora', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            InkWell(
              onTap: isReviewable ? _selectDateTime : null,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(DateFormat('dd/MM/yyyy HH:mm').format(_date)),
              ),
            ),
            const SizedBox(height: 16),
            if (isReviewable)
              CorrectedBalanceNotice(
                accounts: [
                  _selectedAccount,
                  if (_type == TransactionType.transfer)
                    _selectedTransferAccount,
                ],
                date: _date,
              ),

            // Transfer destination account (only shown for transfers)
            if (_type == TransactionType.transfer) ...[
              Text(
                'Cuenta destino *',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: isReviewable ? _selectTransferAccount : null,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    suffixIcon: isReviewable
                        ? const Icon(Icons.arrow_drop_down)
                        : null,
                  ),
                  child: Text(
                    _selectedTransferAccount?.name ??
                        'Seleccionar cuenta destino',
                    style: TextStyle(
                      color: _selectedTransferAccount != null
                          ? null
                          : Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Amount received at destination
              TextFormField(
                controller: _valueInDestinyController,
                readOnly: !isReviewable,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Monto recibido (neto)',
                  helperText:
                      'Monto que llega a la cuenta destino (sin comision)',
                  suffixText: _selectedTransferAccount?.currency.code,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (_type != TransactionType.transfer) return null;
                  final account = _selectedTransferAccount;
                  final error = _amountError(value, account);
                  if (error != null) return error;

                  final parsed = _readAmount(value!, account)!;
                  final amount = _readAmount(
                    _amountController.text,
                    _selectedAccount,
                  );
                  final currency = account?.currency.code;
                  if (amount == null || currency == null) return null;
                  if (currency == _currencyId) {
                    return parsed > amount
                        ? 'No puede ser mayor que el monto'
                        : null;
                  }
                  return parsed == amount
                      ? 'Escribe el monto en $currency'
                      : null;
                },
              ),
              const SizedBox(height: 16),
            ],

            // Category selector (hidden for transfers)
            if (_type != TransactionType.transfer) ...[
              Row(
                children: [
                  Text(
                    'Categoria (opcional)',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  if (_categoryIsAiSuggested) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: isReviewable ? _selectCategory : null,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    suffixIcon: isReviewable
                        ? const Icon(Icons.arrow_drop_down)
                        : null,
                  ),
                  child: Text(
                    _selectedCategory?.name ?? 'Sin categoria',
                    style: TextStyle(
                      color: _selectedCategory != null
                          ? null
                          : Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
              if (_categoryIsAiSuggested && isReviewable) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        setState(() => _categoryIsAiSuggested = false);
                      },
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Aceptar sugerencia'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await _selectCategory();
                        if (!mounted) return;
                        setState(() => _categoryIsAiSuggested = false);
                      },
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Cambiar'),
                    ),
                  ],
                ),
              ],
              if ((_isCategoryLearned || _isAccountLearned) &&
                  isReviewable &&
                  _type.databaseValue == pi.type) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.history, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        Translations.of(context).pending_imports.learned,
                      ),
                    ),
                    TextButton(
                      onPressed: _isSaving ? null : _forgetLearned,
                      child: Text(
                        Translations.of(context).pending_imports.forget,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
            ],

            // Counterparty
            TextFormField(
              controller: _counterpartyController,
              readOnly: !isReviewable,
              decoration: const InputDecoration(
                labelText: 'Contraparte',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              readOnly: !isReviewable,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notas',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Collapsible raw text section
            ExpansionTile(
              title: const Text('Ver texto original capturado'),
              tilePadding: EdgeInsets.zero,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SelectableText(
                    pi.rawText,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Action buttons
            if (isReviewable) ...[
              FilledButton.icon(
                onPressed: _isSaving ? null : _confirmAndSave,
                icon: const Icon(Icons.check),
                label: const Text('Confirmar y guardar'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _reject,
                icon: const Icon(Icons.block),
                label: const Text('Rechazar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isSaving ? null : () => Navigator.pop(context),
                child: const Text('Posponer'),
              ),
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Future<void> _selectAccount() async {
    final result = await showAccountSelectorBottomSheet(
      context,
      AccountSelectorModal(
        allowMultiSelection: false,
        filterSavingAccounts: false,
        currencyCode: _currencyId,
      ),
    );
    if (result != null && result.isNotEmpty && mounted) {
      setState(() {
        _selectedAccount = result.first;
        _isAccountLearned = false;
      });
    }
  }

  Future<void> _selectTransferAccount() async {
    final result = await showAccountSelectorBottomSheet(
      context,
      AccountSelectorModal(
        allowMultiSelection: false,
        filterSavingAccounts: false,
      ),
    );
    if (result != null && result.isNotEmpty && mounted) {
      setState(() => _setTransferAccount(result.first));
    }
  }

  Future<void> _selectCategory() async {
    final categoryTypes = _type == TransactionType.income
        ? [CategoryType.I, CategoryType.B]
        : [CategoryType.E, CategoryType.B];

    final result = await showCategoryPickerModal(
      context,
      modal: CategoryPicker(
        selectedCategory: _selectedCategory,
        categoryType: categoryTypes,
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _selectedCategory = result;
        _categoryIsAiSuggested = false;
        _isCategoryLearned = false;
      });
    }
  }

  Future<void> _selectDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _date,
      // An older date can have been captured
      firstDate: _date.year < 2020 ? _date : DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    if (pickedTime == null || !mounted) return;

    setState(() {
      _date = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  void _showMessage(
    String message, {
    Color? color,
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: duration,
      ),
    );
  }

  Future<void> _confirmAndSave() async {
    // Another tap before the button is disabled
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final account = _selectedAccount;
    final isTransfer = _type == TransactionType.transfer;
    final transferAccount = isTransfer ? _selectedTransferAccount : null;

    if (account == null) return _showMessage('Selecciona una cuenta');
    if (account.currency.code != _currencyId) {
      return _showMessage('La cuenta no es en $_currencyId');
    }
    if (isTransfer && transferAccount == null) {
      return _showMessage('Selecciona una cuenta destino');
    }
    if (transferAccount?.id == account.id) {
      return _showMessage('Las cuentas tienen que ser distintas');
    }
    setState(() => _isSaving = true);

    try {
      final older = await accountOpenedAfter(widget.pendingImport, _date, [
        account,
        ?transferAccount,
      ]);
      if (older != null) return _refuseBeforeOpening(older);

      await _unionsLoaded;
      if (_unions.isNotEmpty && !await _askToSaveSeparately()) {
        if (mounted) setState(() => _isSaving = false);
        return;
      }
      if (!mounted) return;

      final category = isTransfer
          ? null
          : _selectedCategory ?? await _resolveFallbackCategoryForType(_type);
      if (!isTransfer && category == null) {
        if (mounted) {
          setState(() => _isSaving = false);
          _showMessage('Selecciona una categoria para guardar');
        }
        return;
      }

      final transaction = importedTransaction(
        type: _type,
        accountId: account.id,
        amount: _readAmount(_amountController.text, account)!,
        date: _date,
        title: _counterpartyController.text,
        notes: _notesController.text,
        categoryId: category?.id,
        receivingAccountId: transferAccount?.id,
        valueInDestiny: isTransfer
            ? _readAmount(_valueInDestinyController.text, transferAccount)!
            : null,
      );

      final isSaved = await saveImported(widget.pendingImport, transaction);
      if (!mounted) return;

      if (isSaved) {
        _showMessage(
          isTransfer ? 'Transferencia registrada' : 'Transaccion registrada',
          color: Colors.green,
        );
      } else {
        _showMessage('Esta propuesta ya habia sido revisada');
      }
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _showMessage('Error al guardar: $e', color: Colors.red);
      }
    }
  }

  /// Nothing can be saved in an account before it was opened.
  void _refuseBeforeOpening(AccountInDB account) {
    if (!mounted) return;
    setState(() => _isSaving = false);
    _showMessage(
      t.pending_imports.before_opening(
        account: account.name,
        // The time too: it can be of the same day
        date: DateFormat('dd/MM/yyyy HH:mm').format(account.date),
      ),
      // There is something to decide
      duration: const Duration(seconds: 10),
    );
  }

  /// Saved on its own, the same money would count twice.
  Future<bool> _askToSaveSeparately() async {
    if (!mounted) return false;
    final texts = t.pending_imports.union;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(texts.separate_title),
            content: Text(texts.separate_body),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(t.ui_actions.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(texts.separate),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _unite(P2pCandidate candidate) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    final texts = t.pending_imports;

    try {
      final accounts = await P2pUnion.instance.accountsFor(candidate);
      if (!mounted) return;
      final chosen = await showDialog<({String crypto, String bank})>(
        context: context,
        builder: (_) => UniteDialog(
          candidate: candidate,
          cryptoAccountId: accounts.crypto,
          bankAccountId: accounts.bank,
        ),
      );
      if (chosen == null) {
        if (mounted) setState(() => _isSaving = false);
        return;
      }

      final older = await P2pUnion.instance.openedAfter(
        candidate,
        cryptoAccountId: chosen.crypto,
        bankAccountId: chosen.bank,
      );
      if (older != null) return _refuseBeforeOpening(older);

      final join = await P2pUnion.instance.join(
        candidate,
        cryptoAccountId: chosen.crypto,
        bankAccountId: chosen.bank,
      );
      if (!mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            join == null ? texts.union.changed : texts.union.united,
          ),
          duration: const Duration(seconds: 10),
          persist: false,
          action: join == null
              ? null
              : SnackBarAction(
                  label: t.ui_actions.undo,
                  onPressed: () => _undoUnion(join, messenger),
                ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Auto-import: union');
      if (mounted) {
        setState(() => _isSaving = false);
        _showMessage(texts.failed, color: Colors.red);
      }
    }
  }

  static Future<void> _undoUnion(
    P2pJoin join,
    ScaffoldMessengerState messenger,
  ) async {
    final texts = t.pending_imports;
    String message;
    try {
      message = await P2pUnion.instance.undo(join)
          ? texts.undone
          : texts.union.undo_failed;
    } catch (e, stack) {
      Logger.recordError(e, stack, reason: 'Auto-import: undo of a union');
      message = texts.failed;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<Category?> _resolveFallbackCategoryForType(
    TransactionType type,
  ) async {
    final categories = await CategoryService.instance.getCategories().first;
    return resolveFallbackCategory(type, categories);
  }

  Future<void> _reject() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rechazar propuesta'),
        content: const Text(
          'Rechazar esta propuesta? No se registrara ninguna transaccion.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Rechazar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final isRejected = await PendingImportService.instance.review(
      widget.pendingImport.id,
      TransactionProposalStatus.rejected,
    );

    if (mounted) {
      _showMessage(
        isRejected
            ? 'Propuesta rechazada'
            : 'Esta propuesta ya habia sido revisada',
      );
      Navigator.pop(context, true);
    }
  }
}
