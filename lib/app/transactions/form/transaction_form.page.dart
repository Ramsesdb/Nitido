import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:nitido/app/accounts/account_selector.dart';
import 'package:nitido/app/categories/selectors/category_picker.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/app/transactions/form/dialogs/amount_selector.dart';
import 'package:nitido/app/transactions/form/widgets/transaction_account_selector_row.dart';
import 'package:nitido/app/transactions/form/widgets/transaction_amount_display.dart';
import 'package:nitido/app/transactions/form/widgets/transaction_date_selector.dart';
import 'package:nitido/app/transactions/form/widgets/transaction_form_fields.dart';
import 'package:nitido/app/transactions/form/widgets/exchange_rate_selector.dart';
import 'package:nitido/app/transactions/form/widgets/fixed_amount_selector.dart';
import 'package:nitido/app/transactions/form/widgets/transaction_selectors.dart';
import 'package:nitido/core/constants/fallback_categories.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/tags/tags_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/database/services/user-setting/default_transaction_values.service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/database/utils/drift_utils.dart';
import 'package:nitido/core/extensions/numbers.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate_table.dart';
import 'package:nitido/core/models/tags/tag.dart';
import 'package:nitido/core/models/transaction/recurrency_data.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/core/models/transaction/transaction_form_field.enum.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/presentation/animations/shake_widget.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/responsive/breakpoint_container.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/corrected_balance_notice.dart';
import 'package:nitido/core/presentation/widgets/inline_info_card.dart';
import 'package:nitido/core/presentation/widgets/persistent_footer_button.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/core/utils/text_field_utils.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:nitido/app/transactions/form/widgets/debt_link_banner.dart';
import 'package:nitido/core/models/debt/debt.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../../core/models/transaction/transaction_type.enum.dart';

class TransactionFormPage extends StatefulWidget {
  const TransactionFormPage({
    super.key,
    this.mode,
    this.fromAccount,
    this.transactionToEdit,
    this.linkedDebt,
    this.receiptPrefill,
    this.voicePrefill,
    this.pendingAttachmentPath,
  });

  const TransactionFormPage.fromReceipt({
    super.key,
    required this.receiptPrefill,
    required this.pendingAttachmentPath,
  }) : mode = null,
       fromAccount = null,
       transactionToEdit = null,
       linkedDebt = null,
       voicePrefill = null;

  const TransactionFormPage.fromVoice({super.key, required this.voicePrefill})
    : mode = null,
      fromAccount = null,
      transactionToEdit = null,
      linkedDebt = null,
      receiptPrefill = null,
      pendingAttachmentPath = null;

  final TransactionType? mode;

  final MoneyTransaction? transactionToEdit;

  final Account? fromAccount;

  /// When non-null, the transaction being created will be pre-linked to this debt.
  final Debt? linkedDebt;

  /// Optional prefill data when coming from receipt OCR review.
  final TransactionProposal? receiptPrefill;

  /// Optional prefill data when coming from the voice quick-expense flow.
  final TransactionProposal? voicePrefill;

  /// Temporary local image path pending attachment persistence after submit.
  final String? pendingAttachmentPath;

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _shakeKey = GlobalKey<ShakeWidgetState>();
  late TabController _tabController;

  // --- Form Fields ---

  double transactionValue = 0;

  TextEditingController valueInDestinyController = TextEditingController();
  double? get valueInDestinyToNumber => parseTypedAmount(
    valueInDestinyController.text,
    decimalPlaces: transferAccount?.currency.decimalPlaces ?? 2,
  );

  Category? selectedCategory;

  Account? fromAccount;
  Account? transferAccount;

  /// The amount read from a receipt or from the voice of the user, in its own
  /// currency. Will be null once the user types another one.
  ({double value, String currency})? _prefilledAmount;

  DateTime date = DateTime.now();

  TransactionStatus? status;

  TextEditingController notesController = TextEditingController();
  TextEditingController titleController = TextEditingController();

  RecurrencyData recurrentRule = const RecurrencyData.noRepeat();

  List<Tag> tags = [];

  // --- Exchange rate ---

  /// Will be null until the rates are loaded
  ExchangeRateTable? _rates;
  StreamSubscription<ExchangeRateTable>? _ratesSubscription;

  /// Where the rate comes from, when the user has already chosen it
  RateSource? _chosenSource;

  /// Rate typed by the user, or the one that the transaction to edit has. If
  /// null, the one that the app knows for the day of the transaction is used.
  double? _ownRate;

  /// Whether the user has typed the amount received in a transfer. If not, it
  /// always follows the amount sent and the rate.
  bool _isValueInDestinyTyped = false;

  /// The amount received that the transaction to edit has, and how it is
  /// displayed in its field
  ({double value, String text})? _savedValueInDestiny;

  // --- Amount agreed in another currency ---

  /// The currency in which a recurrent income or expense was agreed, when it is
  /// not the one of the account. [transactionValue] is then only an estimate.
  String? _fixedCurrency;
  double _fixedAmount = 0;
  RateSource _fixedSource = RateSource.bcv;

  Map<String, CurrencyInDB> _currencies = const {};

  bool get _canBeFixed =>
      recurrentRule.isRecurrent && transactionType.isIncomeOrExpense;

  /// The market of its rate. Null when there are no bolivars.
  RateSource? get _fixedMarket =>
      [_fixedCurrency, fromAccount?.currencyId].contains('VES')
      ? _fixedSource
      : null;

  double? get _fixedValueToday => switch ((_fixedCurrency, fromAccount)) {
    (final currency?, final account?) => _rates?.convertFixed(
      _fixedAmount,
      from: currency,
      to: account.currency,
      source: _fixedMarket?.dbValue,
    ),
    _ => null,
  };

  void _setFixedCurrency(String code) {
    final account = fromAccount!;
    final currency = _currencies[code];

    _update(() {
      _fixedCurrency = code == account.currencyId ? null : code;
      if (_fixedCurrency == null || currency == null) return;

      // The same money, until the user types the agreed amount
      _fixedAmount =
          _rates?.convertFixed(
            transactionValue,
            from: account.currencyId,
            to: currency,
            source: _fixedMarket?.dbValue,
          ) ??
          0;
      _prefilledAmount = null;
    });
  }

  void _updateFixedValue() {
    if (_fixedCurrency == null) return;

    if (_canBeFixed && fromAccount?.currencyId == _fixedCurrency) {
      transactionValue = _fixedAmount;
      _fixedCurrency = null;
    } else if (!_canBeFixed) {
      _fixedCurrency = null;
    } else if (_rates != null) {
      transactionValue = _fixedValueToday ?? 0;
      _chosenSource = _fixedMarket;
      _ownRate = null;
    }
  }

  /// The currencies whose exchange rate has to be saved: the ones of the two
  /// accounts of a transfer, or the one of the account and the preferred one in
  /// the rest. Will be null if both are the same.
  ({String from, String to})? get _rateCurrencies {
    final from = fromAccount?.currencyId;
    final to = transactionType.isTransfer
        ? transferAccount?.currencyId
        : appStateSettings[SettingKey.preferredCurrency] ??
              ExchangeRateTable.baseCurrency;

    return from == null || to == null || from == to
        ? null
        : (from: from, to: to);
  }

  /// Whether the amount received in a transfer is not the same one that was
  /// sent
  bool get _hasValueInDestiny =>
      transactionType.isTransfer &&
      (_rateCurrencies != null || _isValueInDestinyTyped);

  /// The rates of the day of the transaction, the default one first
  Map<RateSource, double> get _knownRates =>
      switch ((_rates, _rateCurrencies)) {
        (final rates?, final currencies?) => rates.ratesBetween(
          currencies.from,
          currencies.to,
          date: date,
          source: appStateSettings[SettingKey.preferredRateSource],
        ),
        _ => const {},
      };

  RateSource? get _rateSource {
    if (_isValueInDestinyTyped) return RateSource.manual;

    final isAvailable =
        _chosenSource == RateSource.manual ||
        _ownRate != null ||
        _knownRates.containsKey(_chosenSource);

    return isAvailable ? _chosenSource : _knownRates.keys.firstOrNull;
  }

  /// How much a unit of the currency of the account is worth in the other one.
  /// See [_rateCurrencies]
  double? get _rate {
    if (_rateCurrencies == null) return null;

    if (_isValueInDestinyTyped) {
      final value = valueInDestinyToNumber;

      return value == null || value <= 0 || transactionValue <= 0
          ? null
          : value / transactionValue;
    }

    return _chosenSource == RateSource.manual
        ? _ownRate
        : _ownRate ?? _knownRates[_rateSource];
  }

  /// Changes something of the form that the exchange rate may depend on
  void _update(VoidCallback change) => setState(() {
    final previousCurrencies = _rateCurrencies;

    change();

    if (_rateCurrencies != previousCurrencies) {
      // They are not for these currencies
      _chosenSource = null;
      _ownRate = null;
      _isValueInDestinyTyped = false;
    }

    _updateFixedValue();
    _updateValueInDestiny();
  });

  void _updateValueInDestiny() {
    if (_isValueInDestinyTyped) return;

    final rate = _hasValueInDestiny ? _rate : null;

    valueInDestinyController.text = rate == null || transactionValue <= 0
        ? ''
        : formatDecimalsForField(
            transactionValue * rate,
            transferAccount!.currency.decimalPlaces,
          );
  }

  void _setAmount(double amount) {
    final rate = _rate;

    _update(() {
      if (_isValueInDestinyTyped && rate != null) {
        // The amount received was the one for the previous amount
        _chosenSource = RateSource.manual;
        _ownRate = rate;
        _isValueInDestinyTyped = false;
      }

      transactionValue = amount;
      _prefilledAmount = null;
    });
  }

  /// The prefilled amount as it was read, when the account has another currency
  String? get _originalAmount {
    final prefilled = _prefilledAmount;

    return prefilled == null ||
            fromAccount == null ||
            fromAccount!.currencyId == prefilled.currency
        ? null
        : '${prefilled.value.toStringAsFixed(2)} ${prefilled.currency}';
  }

  /// Keeps the value of the prefilled amount when the account has another
  /// currency. Without a rate the user has to type it: the number alone would
  /// be another amount of money.
  void _convertPrefilledAmount() {
    final prefilled = _prefilledAmount;
    final account = fromAccount;
    if (prefilled == null || account == null) return;

    final converted = prefilled.currency == account.currencyId
        ? prefilled.value
        : _rates?.convert(
            prefilled.value,
            from: prefilled.currency,
            to: account.currencyId,
            date: date,
            source: appStateSettings[SettingKey.preferredRateSource],
          );

    transactionValue = (converted ?? 0).roundWithDecimals(
      account.currency.decimalPlaces,
    );
  }

  void _warnAboutPrefilledAmount() {
    if (_originalAmount == null) return;

    final from = _prefilledAmount!.currency;
    final to = fromAccount!.currencyId;
    final error = t.transaction.receipt_import.error;

    NitidoSnackbar.warning(
      SnackbarParams(
        transactionValue == 0
            ? error.amount_without_rate(from: from, to: to)
            : error.amount_converted(from: from, to: to),
      ),
    );
  }

  void _setFromAccount(Account account) {
    _update(() {
      fromAccount = account;
      _convertPrefilledAmount();
    });
    _warnAboutPrefilledAmount();
  }

  void _setDate(DateTime newDate) {
    final previousValue = transactionValue;

    _update(() {
      if (!DateUtils.isSameDay(newDate, date) &&
          _chosenSource != RateSource.manual) {
        // It was the rate of the previous day
        _ownRate = null;
      }

      date = newDate;
      _convertPrefilledAmount();
    });

    if (transactionValue != previousValue) _warnAboutPrefilledAmount();
  }

  // --- End Form Fields ---

  bool _isSaving = false;

  bool get isEditMode => widget.transactionToEdit != null;

  late TransactionType transactionType;

  @override
  void initState() {
    super.initState();

    if (widget.transactionToEdit != null) {
      transactionType = widget.transactionToEdit!.type;
    } else if (widget.mode != null) {
      transactionType = widget.mode!;
    } else {
      final defaultTypeStr =
          appStateSettings[SettingKey.defaultTransactionType];

      if (defaultTypeStr != null) {
        transactionType =
            TransactionType.values.firstWhereOrNull(
              (e) => e.name == defaultTypeStr,
            ) ??
            TransactionType.expense;
      } else {
        transactionType = TransactionType.expense;
      }
    }

    _tabController = TabController(
      length: 3,
      initialIndex: transactionType.index,
      vsync: this,
    );

    _tabController.addListener(_onTabSelectionChanged);

    if (appStateSettings[SettingKey.preferredRateSource] ==
        RateSource.paralelo.dbValue) {
      _fixedSource = RateSource.paralelo;
    }
    CurrencyService.instance.getAllCurrencies().first.then((currencies) {
      if (!mounted || currencies == null) return;
      setState(() => _currencies = {for (final c in currencies) c.code: c});
    });

    _ratesSubscription = ExchangeRateService.instance.watchRates().listen(
      (rates) => _update(() {
        _rates = rates;
        // It may have been waiting for a rate
        if (transactionValue == 0) _convertPrefilledAmount();
      }),
    );

    if (widget.transactionToEdit != null) {
      _fillForm(widget.transactionToEdit!);
      return;
    }

    if (widget.receiptPrefill != null) {
      _initializeFromReceipt(widget.receiptPrefill!);
      return;
    }

    if (widget.voicePrefill != null) {
      _initializeFromReceipt(widget.voicePrefill!, fromVoice: true);
      return;
    }

    _initializeFormValues();
  }

  @override
  void dispose() {
    _ratesSubscription?.cancel();
    _tabController.dispose();
    valueInDestinyController.dispose();
    notesController.dispose();
    titleController.dispose();
    super.dispose();
  }

  void _onTabSelectionChanged() => _update(() {
    transactionType = TransactionType.values.elementAt(_tabController.index);

    // Function to execute when the transaction mode change:
    if (transactionType.isTransfer && transactionValue.isNegative) {
      transactionValue = transactionValue * -1;
    }

    if (selectedCategory != null &&
        !transactionType.isTransfer &&
        !selectedCategory!.type.matchWithTransactionType(transactionType)) {
      // Unselect the selected category if the transactionType don't match
      selectedCategory = null;
    }
  });

  /// Set default values when opening the form (in create mode)
  Future<void> _initializeFormValues() async {
    final settings = await DefaultTransactionValuesService.instance
        .getAllSettings()
        .first;
    var lastTr = DefaultTransactionValuesService.lastCreatedTransaction.value;
    if (lastTr != null) {
      // Nothing of a movement of a hidden account is shown: neither its note
      // nor its category, date...
      final shown = await HiddenModeService.instance.visibleAccounts().first;
      final used = lastTr.transaction;
      if ([
        used.accountID,
        ?used.receivingAccountID,
      ].any((id) => !shown.any((a) => a.id == id))) {
        lastTr = null;
      }
    }

    bool useLast(TransactionFormField f) =>
        settings.lastUsedFields.contains(f) && lastTr != null;

    // 1. Account
    if (widget.fromAccount != null) {
      fromAccount = widget.fromAccount;
    } else if (useLast(TransactionFormField.account)) {
      final acc = await AccountService.instance
          .getAccountById(lastTr!.transaction.accountID)
          .first;
      if (acc != null) fromAccount = acc;
    }

    // If still null (or not using last), use default logic (first available account)
    if (fromAccount == null) {
      final accounts = await AccountService.instance
          .getAccounts(
            predicate: (acc, curr) => buildDriftExpr([
              acc.type.equalsValue(AccountType.saving).not(),
              acc.closingDate.isNull(),
            ]),
            limit: transactionType.isTransfer ? 2 : 1,
          )
          .first;

      if (accounts.isNotEmpty) {
        fromAccount = accounts[0];
        if (transactionType.isTransfer && accounts.length > 1) {
          transferAccount = accounts[1];
        }
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _displayAmountModal(context);
    });

    // 2. Category
    String? categoryIdToLoad;
    if (useLast(TransactionFormField.category)) {
      categoryIdToLoad = lastTr!.transaction.categoryID;
    } else {
      categoryIdToLoad = settings.values.categoryId;
    }

    if (categoryIdToLoad != null) {
      selectedCategory = await CategoryService.instance
          .getCategoryById(categoryIdToLoad)
          .first;
      // category loaded
    }

    // 3. Status
    if (useLast(TransactionFormField.status)) {
      status = lastTr!.transaction.status;
    } else {
      status = settings.values.status;
    }

    // 4. Tags
    List<String>? tagIdsToLoad;
    if (useLast(TransactionFormField.tags)) {
      tagIdsToLoad = lastTr!.tagIds;
    } else {
      tagIdsToLoad = settings.values.tagIds;
    }

    if (tagIdsToLoad != null && tagIdsToLoad.isNotEmpty) {
      tags = await TagService.instance
          .getTags(filter: (t) => t.id.isIn(tagIdsToLoad!))
          .first;
    }

    // 5. Date
    if (useLast(TransactionFormField.date)) {
      date = lastTr!.transaction.date;
    }

    if (!mounted) return;

    // 6. Note
    if (useLast(TransactionFormField.note)) {
      notesController.text = lastTr!.transaction.notes ?? '';
    }

    setState(_updateValueInDestiny);
  }

  void submitForm() {
    if (_isSaving) return; // Prevent duplicate submissions

    final t = Translations.of(context);

    // Defense-in-depth for the XOR CHECK constraint on `transactions`
    // (categoryID vs receivingAccountID). The receipt OCR path always assigns
    // a fallback category, but manual edits could still clear it.
    if (transactionType.isIncomeOrExpense && selectedCategory == null) {
      _shakeKey.currentState?.shake();
      NitidoSnackbar.warning(
        SnackbarParams(t.transaction.form.validators.category_required),
      );
      return;
    }

    if (transactionType.isTransfer && transferAccount == null) {
      _shakeKey.currentState?.shake();
      return;
    }

    if (transactionType.isTransfer && transferAccount!.id == fromAccount!.id) {
      _shakeKey.currentState?.shake();
      NitidoSnackbar.warning(
        SnackbarParams(
          t.transaction.form.validators.transfer_between_same_accounts,
        ),
      );
      return;
    }

    if (_fixedCurrency != null &&
        _fixedAmount != 0 &&
        _fixedValueToday == null) {
      NitidoSnackbar.warning(
        SnackbarParams(t.currencies.exchange_rate_not_available),
      );

      return;
    }

    if (transactionValue == 0) {
      NitidoSnackbar.warning(
        SnackbarParams(t.transaction.form.validators.zero),
      );

      return;
    }

    if (transactionValue < 0 && transactionType.isTransfer) {
      NitidoSnackbar.warning(
        SnackbarParams(t.transaction.form.validators.negative_transfer),
      );

      return;
    }

    if (fromAccount != null && fromAccount!.date.compareTo(date) > 0) {
      NitidoSnackbar.warning(
        SnackbarParams(
          t.transaction.form.validators.date_after_account_creation,
        ),
      );

      return;
    }

    final valueInDestiny = _hasValueInDestiny
        ? _savedValueInDestiny?.text == valueInDestinyController.text
              // Do not lose the decimals that are not displayed
              ? _savedValueInDestiny!.value
              : valueInDestinyToNumber
        : null;

    if (valueInDestiny == null
        ? transactionType.isTransfer && _rateCurrencies != null
        : valueInDestiny <= 0) {
      NitidoSnackbar.warning(
        SnackbarParams(t.transfer.form.value_in_destiny.required),
      );

      return;
    }

    setState(() => _isSaving = true);

    final original = widget.transactionToEdit;
    final newTrID = original?.id ?? generateUUID();

    // When the preferred currency is now the one of the account, there is no
    // rate to choose, but the debts still use the one that was applied
    final keptRate =
        _rateCurrencies == null &&
            !transactionType.isTransfer &&
            original?.exchangeRateCurrency != null &&
            original?.accountID == fromAccount!.id &&
            DateUtils.isSameDay(original?.date, date)
        ? original
        : null;

    final transactionToPost = TransactionInDB(
      id: newTrID,
      date: date,
      type: transactionType,
      accountID: fromAccount!.id,
      value: transactionType == TransactionType.expense
          ? transactionValue * -1
          : transactionValue,
      isHidden: original?.isHidden ?? false,
      status: date.compareTo(DateTime.now()) > 0
          ? TransactionStatus.pending
          : (status ??
                TransactionStatus.reconciled), // Default to reconciled if null
      notes: notesController.text.isEmpty ? null : notesController.text,
      title: titleController.text.isEmpty ? null : titleController.text,
      intervalEach: recurrentRule.intervalEach,
      intervalPeriod: recurrentRule.intervalPeriod,
      endDate: recurrentRule.ruleRecurrentLimit?.endDate,
      remainingTransactions:
          recurrentRule.ruleRecurrentLimit?.remainingIterations,
      valueInDestiny: valueInDestiny,
      categoryID: transactionType.isIncomeOrExpense
          ? selectedCategory?.id
          : null,
      receivingAccountID: transactionType.isTransfer
          ? transferAccount?.id
          : null,
      exchangeRateApplied: _rate ?? keptRate?.exchangeRateApplied,
      exchangeRateSource: _rate == null
          ? keptRate?.exchangeRateSource
          : _rateSource?.dbValue,
      exchangeRateCurrency: _rate == null
          ? keptRate?.exchangeRateCurrency
          : (transactionType.isTransfer ? null : _rateCurrencies!.to),
      fixedValue: _fixedCurrency == null
          ? null
          : transactionType == TransactionType.expense
          ? -_fixedAmount
          : _fixedAmount,
      fixedCurrency: _fixedCurrency,
      fixedRateSource: _fixedCurrency == null ? null : _fixedMarket?.dbValue,
      debtId: widget.linkedDebt?.id ?? original?.debtId,
      createdBy: original?.createdBy,
      modifiedBy: original?.modifiedBy,
      createdAt: original?.createdAt ?? DateTime.now(),
      modifiedAt: original != null ? DateTime.now() : null,
      locAddress: original?.locAddress,
      locLatitude: original?.locLatitude,
      locLongitude: original?.locLongitude,
    );

    Future<int> postCall;

    if (isEditMode) {
      postCall = TransactionService.instance.updateTransaction(
        transactionToPost,
      );
    } else {
      postCall = TransactionService.instance.insertTransaction(
        transactionToPost,
      );
    }

    postCall
        .then((value) async {
          final db = AppDB.instance;

          final existingTags = widget.transactionToEdit?.tags ?? [];

          // Tags to remove: present in the current transaction but not in the new tags list
          final tagsToRemove = existingTags
              .where(
                (existingTag) =>
                    !tags.any((newTag) => newTag.id == existingTag.id),
              )
              .toList();

          // Tags to add: present in the new tags list but not in the current transaction
          final tagsToAdd = tags
              .where(
                (newTag) => !existingTags.any(
                  (existingTag) => existingTag.id == newTag.id,
                ),
              )
              .toList();

          try {
            // Remove tags
            for (final tag in tagsToRemove) {
              await (db.delete(db.transactionTags)..where(
                    (tbl) =>
                        tbl.tagID.isValue(tag.id) &
                        tbl.transactionID.isValue(newTrID),
                  ))
                  .go();
            }

            // Add new tags
            await TagService.instance.linkTagsToTransaction(
              transactionId: newTrID,
              tagIds: tagsToAdd.map((t) => t.id).toList(),
            );

            final pendingPath = widget.pendingAttachmentPath;
            if (!isEditMode && pendingPath != null && pendingPath.isNotEmpty) {
              final pendingFile = File(pendingPath);
              if (pendingFile.existsSync()) {
                await AttachmentsService.instance.attach(
                  ownerType: AttachmentOwnerType.transaction,
                  ownerId: newTrID,
                  sourceFile: pendingFile,
                  role: 'receipt',
                );
                try {
                  pendingFile.deleteSync();
                } on FileSystemException {
                  // Ignore cleanup races; attachment was already persisted.
                }
              }
            }

            DefaultTransactionValuesService.lastCreatedTransaction.value = (
              transaction: transactionToPost,
              tagIds: tags.map((t) => t.id).toList(),
            );

            // Show success message FIRST
            NitidoSnackbar.success(
              SnackbarParams(
                isEditMode
                    ? t.transaction.edit_success
                    : t.transaction.new_success,
              ),
            );

            // Delay to show Snackbar, then navigate
            await Future.delayed(const Duration(milliseconds: 800));
            RouteUtils.popRoute();
          } catch (error) {
            if (mounted) {
              setState(() => _isSaving = false);
              RouteUtils.popRoute();
            }
            NitidoSnackbar.error(SnackbarParams.fromError(error));
          }
        })
        .catchError((error) {
          if (mounted) setState(() => _isSaving = false);
          NitidoSnackbar.error(SnackbarParams.fromError(error));
        });
  }

  Future<void> _initializeFromReceipt(
    TransactionProposal prefill, {
    bool fromVoice = false,
  }) async {
    transactionType = prefill.type;
    _tabController.animateTo(transactionType.index);

    final currency = prefill.currencyId.toUpperCase();

    transactionValue = prefill.amount.abs();
    _prefilledAmount = (value: transactionValue, currency: currency);
    // Defense-in-depth vs. LLM-hallucinated stale dates reaching the full
    // form on the voice flow: if the proposal date is clearly stale (>7
    // days old) treat it as missing and default to now. Receipts can
    // legitimately have old dates (scanning an old invoice) so we only
    // apply this guard when the prefill came from voice capture.
    final nowTs = DateTime.now();
    final proposalDate = prefill.date;
    if (fromVoice &&
        proposalDate.isBefore(nowTs.subtract(const Duration(days: 7)))) {
      date = nowTs;
    } else {
      date = proposalDate;
    }
    // The text of a receipt has data that the user has not chosen to save, and
    // the notes are uploaded with the transaction
    notesController.text = fromVoice
        ? prefill.rawText
        : prefill.bankRef == null
        ? ''
        : '${t.transaction.receipt_import.field.reference}: ${prefill.bankRef}';
    titleController.text = prefill.counterpartyName ?? '';

    if (prefill.accountId != null) {
      fromAccount = await AccountService.instance
          .getAccountById(prefill.accountId!)
          .first;
    }

    // The amount can only go to an account with its currency. Without one, the
    // user has to choose it.
    if (fromAccount?.currencyId != currency) {
      final accounts = await AccountService.instance
          .getAccounts(
            predicate: (acc, curr) => buildDriftExpr([
              acc.type.equalsValue(AccountType.saving).not(),
              acc.closingDate.isNull(),
              acc.currencyId.equals(currency),
            ]),
            limit: 1,
          )
          .first;

      fromAccount = accounts.firstOrNull;
    }

    final categoryId = prefill.proposedCategoryId;
    if (categoryId != null && transactionType.isIncomeOrExpense) {
      final categories = await CategoryService.instance.getCategories().first;

      selectedCategory =
          categories.firstWhereOrNull(
            (c) =>
                c.id == categoryId &&
                c.type.matchWithTransactionType(transactionType),
          ) ??
          resolveFallbackCategorySync(transactionType, categories);
    }

    if (!mounted) return;

    if (fromAccount == null) {
      NitidoSnackbar.warning(
        SnackbarParams(
          t.transaction.receipt_import.error.no_account(currency: currency),
        ),
      );
    }

    setState(_updateValueInDestiny);
  }

  Future<List<Account>?> showAccountSelector(Account? account) {
    return showAccountSelectorBottomSheet(
      context,
      AccountSelectorModal(
        allowMultiSelection: false,
        filterSavingAccounts: transactionType.isIncomeOrExpense,
        includeArchivedAccounts: false,
        selectedAccounts: [?account],
      ),
    );
  }

  Future<void> selectCategory() async {
    final modalRes = await showCategoryPickerModal(
      context,
      modal: CategoryPicker(
        selectedCategory: selectedCategory,
        categoryType: transactionType == TransactionType.expense
            ? [CategoryType.E, CategoryType.B]
            : [CategoryType.I, CategoryType.B],
      ),
    );

    if (modalRes != null) {
      setState(() {
        selectedCategory = modalRes;
      });
    }
  }

  void _fillForm(MoneyTransaction transaction) {
    fromAccount = transaction.account;
    transferAccount = transaction.receivingAccount;
    date = transaction.date;
    status = transaction.status;
    selectedCategory = transaction.category;
    recurrentRule = transaction.recurrentInfo;
    tags = [...transaction.tags];

    notesController.text = transaction.notes ?? '';
    titleController.text = transaction.title ?? '';
    transactionValue = transaction.value;
    transactionType = transaction.type;

    if (transactionType == TransactionType.expense) {
      transactionValue = transactionValue * -1;
    }

    if ((transaction.fixedValue, transaction.fixedCurrency) case (
      final value?,
      final currency?,
    )) {
      _fixedCurrency = currency;
      _fixedAmount = transactionType == TransactionType.expense
          ? -value
          : value;
      if (transaction.fixedRateSource case final source?) {
        _fixedSource = RateSource.fromDb(source);
      }

      return;
    }

    final valueInDestiny = transaction.valueInDestiny?.abs();

    if (_rateCurrencies == null) {
      // Both accounts have the same currency. It only has to be displayed if
      // some money was lost on the way.
      if (valueInDestiny != null && valueInDestiny != transactionValue) {
        valueInDestinyController.text = formatDecimalsForField(
          valueInDestiny,
          transferAccount!.currency.decimalPlaces,
        );
        _savedValueInDestiny = (
          value: valueInDestiny,
          text: valueInDestinyController.text,
        );
        _isValueInDestinyTyped = true;
      }

      return;
    }

    // A rate to another currency than the one of the form is not the one to edit
    final isSameRate =
        transaction.isTransfer ||
        transaction.exchangeRateCurrency == _rateCurrencies!.to;

    _ownRate = valueInDestiny != null && transactionValue != 0
        ? valueInDestiny / transactionValue
        : isSameRate
        ? transaction.exchangeRateApplied
        : null;

    if (_ownRate != null) {
      _chosenSource = RateSource.fromDb(transaction.exchangeRateSource);
    }

    if (valueInDestiny != null) {
      _updateValueInDestiny();
      _savedValueInDestiny = (
        value: valueInDestiny,
        text: valueInDestinyController.text,
      );
    }
  }

  TabBar _buildTypeTabs(BuildContext context) {
    final colors = AppColors.of(context);
    final pill = BorderRadius.circular(999);

    return TabBar(
      controller: _tabController,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      indicator: BoxDecoration(
        color: transactionType.color(context).withValues(alpha: 0.16),
        borderRadius: pill,
      ),
      indicatorWeight: 0,
      splashBorderRadius: pill,
      dividerColor: Colors.transparent,
      labelColor: switch (transactionType) {
        TransactionType.expense => colors.dangerText,
        TransactionType.income => colors.successText,
        TransactionType.transfer => Theme.of(context).colorScheme.onSurface,
      },
      unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
      labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
      labelPadding: const EdgeInsets.symmetric(horizontal: 10),
      tabs: TransactionType.values
          .map(
            (tType) => Tab(
              // Smaller when there is no space, and never cut
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(tType.displayName(context)),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildFieldsCard(List<Widget> fields) {
    final decoration = cardSurfaceDecoration(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: DecoratedBox(
        decoration: decoration,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: decoration.borderRadius,
          clipBehavior: Clip.antiAlias,
          child: Column(children: fields),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        TransactionAmountDisplay(
          transactionType: transactionType,
          transactionValue: _fixedCurrency == null
              ? transactionValue
              : _fixedAmount,
          currency: _currencies[_fixedCurrency],
          fromAccount: fromAccount,
          onTap: () => _displayAmountModal(context),
        ),
        if (_originalAmount case final amount?)
          InlineInfoCard(
            mode: InlineInfoCardMode.info,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            text: t.transaction.receipt_import.original_amount(amount: amount),
          ),
        TransactionAccountSelectorRow(
          transactionType: transactionType,
          fromAccount: fromAccount,
          transferAccount: transferAccount,
          selectedCategory: selectedCategory,
          shakeKey: _shakeKey,
          onFromAccountTap: () async {
            final modalRes = await showAccountSelector(fromAccount);
            if (modalRes != null && modalRes.isNotEmpty) {
              _setFromAccount(modalRes.first);
            }
          },
          onTransferAccountTap: () async {
            final modalRes = await showAccountSelector(transferAccount);
            if (modalRes != null && modalRes.isNotEmpty) {
              _update(() => transferAccount = modalRes.first);
            }
          },
          onCategoryTap: () => selectCategory(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    final divider = Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: Theme.of(
        context,
      ).colorScheme.outlineVariant.withValues(alpha: 0.5),
    );

    final formFields = [
      _buildFieldsCard([
        TransactionTitleField(controller: titleController),
        divider,
        TransactionDateSelector(
          date: date,
          fromAccount: fromAccount,
          onDateChanged: _setDate,
        ),
        divider,
        TransactionRecurrencySelector(
          recurrentRule: recurrentRule,
          onRecurrencyChanged: (newRule) =>
              _update(() => recurrentRule = newRule),
        ),
        divider,
        TransactionStatusSelector(
          date: date,
          status: status,
          onStatusChanged: (newStatus) => setState(() => status = newStatus),
        ),
        divider,
        TransactionTagsSelector(
          tags: tags,
          onTagsChanged: (newTags) => setState(() => tags = newTags),
        ),
        if (_hasValueInDestiny) ...[
          divider,
          TransactionValueInDestinyField(
            controller: valueInDestinyController,
            transferAccount: transferAccount,
            onChanged: () => setState(() => _isValueInDestinyTyped = true),
          ),
        ],
      ]),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: CorrectedBalanceNotice(
          accounts: [
            fromAccount,
            if (transactionType.isTransfer) transferAccount,
          ],
          date: date,
        ),
      ),
      if (fromAccount case final account? when _canBeFixed)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: FixedAmountSelector(
            accountCurrency: account.currency,
            currency: _fixedCurrency ?? account.currencyId,
            source: _fixedMarket,
            valueToday: _fixedValueToday,
            onCurrencySelected: _setFixedCurrency,
            onSourceSelected: (source) => _update(() => _fixedSource = source),
          ),
        ),
      if ((_rates, _rateCurrencies) case (
        _?,
        final currencies?,
      ) when _fixedCurrency == null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ExchangeRateSelector(
            key: ValueKey(currencies),
            fromCurrency: currencies.from,
            toCurrency: currencies.to,
            knownRates: _knownRates,
            rate: _rate,
            source: _rateSource,
            onKnownRateSelected: (source) => _update(() {
              _chosenSource = source;
              _ownRate = null;
              _isValueInDestinyTyped = false;
            }),
            onRateTyped: (rate) => _update(() {
              _chosenSource = RateSource.manual;
              _ownRate = rate;
              _isValueInDestinyTyped = false;
            }),
          ),
        ),
      _buildFieldsCard([
        TransactionDescriptionField(controller: notesController),
      ]),
    ];

    return SafeArea(
      bottom: false,
      left: false,
      right: false,
      top: BreakPoint.of(context).isLargerOrEqualTo(BreakpointID.md),
      child: PageFramework(
        title: isEditMode
            ? t.transaction.edit
            : transactionType == TransactionType.transfer
            ? t.transfer.create
            : transactionType == TransactionType.expense
            ? t.transaction.new_expense
            : t.transaction.new_income,
        appBarBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
        // The amount and the account below it do not scroll either
        appBarScrolledUnderElevation: 0,
        tabBar: _buildTypeTabs(context),
        persistentFooterButtons: [
          PersistentFooterButton(
            child: FilledButton.icon(
              key: const ValueKey('transaction_form_save_button'),
              onPressed: _isSaving || fromAccount == null
                  ? null
                  : () {
                      if (_formKey.currentState!.validate()) {
                        _formKey.currentState!.save();

                        submitForm();
                      } else {
                        NitidoSnackbar.error(
                          SnackbarParams(t.general.validations.form_error),
                        );
                      }
                    },
              icon: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(
                _isSaving
                    ? t.general.saving
                    : (isEditMode ? t.transaction.edit : t.transaction.create),
              ),
            ),
          ),
        ],
        body: Form(
          key: _formKey,
          child: BreakpointContainer(
            mdChild: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(children: [_buildHeader(context)]),
                  ),
                ),
                const VerticalDivider(thickness: 2),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 16,
                    ),
                    child: Column(children: formFields),
                  ),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // With the keyboard open on a small screen, the header gives
                  // up room so that the field being typed stays visible
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: math.max(0, constraints.maxHeight - 72),
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      child: Column(
                        children: [
                          _buildHeader(context),
                          if (widget.linkedDebt != null)
                            DebtLinkBanner(debt: widget.linkedDebt!),
                        ],
                      ),
                    ),
                  ),
                  //   const Divider(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(top: 4, bottom: 12),
                      child: Column(children: formFields),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _displayAmountModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => AmountSelector(
        title: t.transaction.form.value,
        initialAmount: _fixedCurrency == null ? transactionValue : _fixedAmount,
        enableSignToggleButton: transactionType.isIncomeOrExpense,
        currency: _currencies[_fixedCurrency] ?? fromAccount?.currency,
        onSubmit: (amount) {
          _fixedCurrency == null
              ? _setAmount(amount)
              : _update(() => _fixedAmount = amount);
          RouteUtils.popRoute();
        },
      ),
    );
  }
}
