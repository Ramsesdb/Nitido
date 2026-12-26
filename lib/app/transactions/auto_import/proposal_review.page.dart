import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/accounts/account_selector.dart';
import 'package:nitido/app/categories/selectors/category_picker.dart';
import 'package:nitido/app/transactions/auto_import/widgets/proposal_origin_chip.dart';
import 'package:nitido/app/transactions/auto_import/widgets/proposal_status_chip.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/constants/fallback_categories.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/binance/binance_balance.dart';
import 'package:nitido/core/utils/uuid.dart';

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
    _currencyId = pi.currencyId == 'USDT' ? 'USD' : pi.currencyId;
    _date = pi.date;

    _valueInDestinyController = TextEditingController(
      text: pi.valueInDestiny == null ? '' : _formatAmount(pi.valueInDestiny!),
    );
    if (_type == TransactionType.transfer && pi.receivingAccountId != null) {
      _resolveTransferAccount(pi.receivingAccountId!);
    }

    // Build auto-populated notes
    final channelTag = pi.channel;
    final bankTag = _bankTagFromSender(pi.sender);
    // What follows the @ is only to tell apart movements with the same reference
    final refTag = pi.bankRef?.split('@').first ?? '-';
    final fee = double.tryParse('${_binanceItem['transactionFee']}') ?? 0;
    _notesController = TextEditingController(
      text:
          '[auto:$channelTag:$bankTag] ref=$refTag'
          '${fee > 0 ? ' comision=${_formatAmount(fee)} ${_binanceItem['coin']}' : ''}',
    );

    // Resolve the account if accountId is present
    if (pi.accountId != null) {
      _resolveAccount(pi.accountId!);
    }

    _resolveInitialCategorySuggestion();
  }

  static String _formatAmount(double amount) =>
      NumberFormat('0.00######', 'en_US').format(amount);

  /// What Binance sent, or nothing for the rest of the channels.
  late final Map<String, dynamic> _binanceItem = () {
    if (widget.pendingImport.channel != CaptureChannel.api.dbValue) {
      return const <String, dynamic>{};
    }
    try {
      return jsonDecode(widget.pendingImport.rawText) as Map<String, dynamic>;
    } catch (_) {
      return const <String, dynamic>{};
    }
  }();

  /// The other side of a P2P order: what was paid or received for the coins.
  ({double amount, String currency})? get _p2pPrice {
    final price = double.tryParse('${_binanceItem['totalPrice']}') ?? 0;
    final fiat = _binanceItem['fiat'];
    return price > 0 && fiat is String ? (amount: price, currency: fiat) : null;
  }

  String _bankTagFromSender(String? sender) {
    if (sender == null) return 'unknown';
    if (sender.contains('bdv') || sender == '2661' || sender == '2662') {
      return 'bdv';
    }
    if (sender.contains('binance')) return 'binance';
    if (sender.contains('zinli')) return 'zinli';
    return sender;
  }

  Future<Account?> _findAccount(String id) async =>
      (await AccountService.instance.getAccounts().first)
          .where((a) => a.id == id)
          .firstOrNull;

  Future<void> _resolveAccount(String accountId) async {
    final account = await _findAccount(accountId);
    // The amount of a movement is saved in the currency of its account
    if (account != null && account.currency.code == _currencyId && mounted) {
      setState(() => _selectedAccount = account);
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
    if (pi.type == TransactionType.transfer.databaseValue &&
        pi.valueInDestiny != null &&
        pi.receivingAccountId == account.id) {
      return;
    }

    final currency = account.currency.code;
    _valueInDestinyController.text = switch (_p2pPrice) {
      _ when _received?.currency == currency => _received!.amount,
      _ when currency == _currencyId => _amountController.text,
      final price? when price.currency == currency => _formatAmount(
        price.amount,
      ),
      // Only the user knows it
      _ => '',
    };
  }

  void _setType(TransactionType type) {
    final previousType = _type;
    if (type == previousType) return;
    _type = type;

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
      if (received == null) return;
      _selectedAccount = null;
      _amountController.text = received.amount;
      _currencyId = received.currency;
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
    final captured = pi.currencyId == 'USDT' ? 'USD' : pi.currencyId;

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

    if (_type != TransactionType.expense || !looksLikeBinanceTransfer) return;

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
    final isReviewable =
        status == TransactionProposalStatus.pending ||
        status == TransactionProposalStatus.duplicate;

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

            // Type toggle
            Text(
              'Tipo de transaccion',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Ingreso'),
                  icon: Icon(Icons.south_east_rounded),
                ),
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Gasto'),
                  icon: Icon(Icons.north_east_rounded),
                ),
                ButtonSegment(
                  value: TransactionType.transfer,
                  label: Text('Transfer.'),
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
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      final parsed = double.tryParse(value);
                      if (parsed == null || parsed <= 0) {
                        return 'Monto invalido';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 110,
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
                  if (value == null || value.isEmpty) return 'Requerido';
                  final parsed = double.tryParse(value);
                  if (parsed == null || parsed <= 0) return 'Monto invalido';

                  final amount = double.tryParse(_amountController.text);
                  final currency = _selectedTransferAccount?.currency.code;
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
      setState(() => _selectedAccount = result.first);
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
      });
    }
  }

  Future<void> _selectDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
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

  void _showMessage(String message, {Color? color}) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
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

      final amount = double.parse(_amountController.text);
      final now = DateTime.now();
      final transaction = TransactionInDB(
        id: generateUUID(),
        date: _date,
        accountID: account.id,
        value: _type == TransactionType.expense ? -amount : amount,
        title: _counterpartyController.text.isNotEmpty
            ? _counterpartyController.text
            : null,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        type: _type,
        categoryID: category?.id,
        receivingAccountID: transferAccount?.id,
        valueInDestiny: isTransfer
            ? double.parse(_valueInDestinyController.text)
            : null,
        isHidden: false,
        // Always set an explicit status. Leaving it NULL silently excludes
        // the transaction from stats/budgets/goals (SQL `status IN (...)`
        // never matches NULL). Mirrors the convention used by the manual
        // transaction form: pending for future-dated rows, reconciled
        // otherwise.
        status: _date.isAfter(now)
            ? TransactionStatus.pending
            : TransactionStatus.reconciled,
        createdAt: now,
      );

      final isSaved = await _save(transaction);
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

  /// Returns `false` if the proposal had already been reviewed.
  Future<bool> _save(TransactionInDB transaction) {
    final pi = widget.pendingImport;
    final service = PendingImportService.instance;

    return AppDB.instance.transaction(() async {
      if (!await service.review(pi.id, TransactionProposalStatus.confirmed)) {
        return false;
      }

      Future<void> save() =>
          TransactionService.instance.insertTransaction(transaction);

      if (pi.channel == CaptureChannel.api.dbValue) {
        await BinanceBalance(AppDB.instance).addMovement(
          accountIds: {transaction.accountID, ?transaction.receivingAccountID},
          date: pi.date,
          save: save,
        );
      } else {
        await save();
      }

      await service.updatePendingImportStatus(
        pi.id,
        TransactionProposalStatus.confirmed,
        createdTransactionId: transaction.id,
      );
      return true;
    });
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
