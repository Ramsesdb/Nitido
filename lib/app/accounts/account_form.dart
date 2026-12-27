import 'dart:async';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/accounts/account_type_selector.dart';
import 'package:nitido/app/accounts/details/balance_correction_modal.dart';
import 'package:nitido/app/categories/form/icon_and_color_selector.dart';
import 'package:nitido/app/layout/page_framework.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/extensions/lists.extensions.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/currency/currency.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/models/supported-icon/supported_icon.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/color_picker/color_picker.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/core/presentation/widgets/currency_selector_modal.dart';
import 'package:nitido/core/presentation/widgets/form_fields/date_form_field.dart';
import 'package:nitido/core/presentation/widgets/form_fields/read_only_form_field.dart';
import 'package:nitido/core/presentation/widgets/icon_selector_modal.dart';
import 'package:nitido/core/presentation/widgets/inline_info_card.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/persistent_footer_button.dart';
import 'package:nitido/core/presentation/widgets/retroactive_preview_dialog.dart';
import 'package:nitido/core/presentation/widgets/show_more_content_button.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/rate_providers/rate_refresh_service.dart';
import 'package:nitido/core/services/supported_icon/supported_icon_service.dart';
import 'package:nitido/core/utils/text_field_utils.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../core/models/transaction/transaction_type.enum.dart';

/// Relative diff threshold that triggers the strong-confirmation flow when
/// editing `trackedSince` on an existing account. If the absolute delta
/// between the current and simulated balance exceeds this fraction of the
/// current balance (and the current balance is non-zero), we require the
/// user to type CONFIRM/CONFIRMAR.
const double _kRetroactiveDiffThreshold = 0.5;

class AccountFormPage extends StatefulWidget {
  const AccountFormPage({super.key, this.account});

  /// Account UUID to edit (if any)
  final Account? account;

  @override
  State<AccountFormPage> createState() => _AccountFormPageState();
}

class _AccountFormPageState extends State<AccountFormPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ibanController = TextEditingController();
  final TextEditingController _swiftController = TextEditingController();
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();

  AccountType _type = AccountType.normal;
  SupportedIcon _icon = SupportedIconService.instance.defaultSupportedIcon;
  Color _color = ColorHex.get(defaultColorPickerOptions.randomItem());
  Currency? _currency;

  late final Account? _accountToEdit;

  /// The balance of the account that is being edited
  late final Stream<double> _balance;

  DateTime _openingDate = DateTime.now();
  DateTime? _closeDate;
  DateTime? _trackedSinceDate;

  Future<void> submitForm() async {
    final accountService = AccountService.instance;

    // What may have changed while the form was open
    final stored = _accountToEdit == null
        ? null
        : await accountService.getAccountById(_accountToEdit.id).first;
    // The synchronization can delete it in the meantime
    if (_accountToEdit != null && stored == null) {
      NitidoSnackbar.warning(SnackbarParams(t.account.form.gone));
      RouteUtils.popRoute();
      return;
    }

    // The initial balance is only written when the account is created: working
    // it out again from the balance would undo what arrived in the meantime
    final iniValue =
        stored?.iniValue ??
        parseTypedAmount(
          _balanceController.text,
          decimalPlaces: _currency!.decimalPlaces,
        )!;

    // Validation: trackedSince cannot be after the closing date.
    if (_trackedSinceDate != null &&
        _closeDate != null &&
        _trackedSinceDate!.isAfter(_closeDate!)) {
      NitidoSnackbar.warning(
        SnackbarParams(t.account.form.tracked_since_validation_after_closing),
      );
      return;
    }

    if (stored != null && !await _fitsCorrections(stored)) return;

    if (!await _confirmChangeToSaving()) return;

    if (_accountToEdit != null) {
      // Check if there are transactions before the opening date of the account:
      if ((await TransactionService.instance
              .getTransactions(
                filters: TransactionFilterSet(
                  accountsIDs: [_accountToEdit.id],
                  maxDate: _openingDate,
                ),
                limit: 2,
              )
              .first)
          .isNotEmpty) {
        NitidoSnackbar.warning(
          SnackbarParams(t.account.form.tr_before_opening_date),
        );

        return;
      }
    }

    // Retroactive balance preview: only when editing an existing account and
    // trackedSince actually changed. If the balance impact is non-negligible
    // we ask for user confirmation (simple or strong) before persisting.
    final isEditing = _accountToEdit != null;
    final trackedSinceChanged =
        isEditing && _trackedSinceDate != _accountToEdit.trackedSince;

    bool needsRetroactiveConfirmation = false;
    double currentBalance = 0;
    double simulatedBalance = 0;

    if (isEditing && trackedSinceChanged) {
      currentBalance = await accountService
          .getAccountMoney(account: _accountToEdit)
          .first;
      simulatedBalance = await accountService
          .getAccountsMoneyPreview(
            accountId: _accountToEdit.id,
            simulatedTrackedSince: _trackedSinceDate,
            convertToPreferredCurrency: false,
          )
          .first;

      if ((currentBalance - simulatedBalance).abs() > 0.005) {
        needsRetroactiveConfirmation = true;
      }
    }

    if (needsRetroactiveConfirmation) {
      final diff = (currentBalance - simulatedBalance).abs();
      final bool isStrong =
          simulatedBalance < 0 ||
          (currentBalance.abs() > 0 &&
              diff / currentBalance.abs() > _kRetroactiveDiffThreshold) ||
          (currentBalance.abs() == 0 && simulatedBalance < 0);

      if (!mounted) return;
      final editingCurrency = _accountToEdit!.currency;
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => isStrong
            ? RetroactiveStrongConfirmDialog(
                currentBalance: currentBalance,
                simulatedBalance: simulatedBalance,
                currency: editingCurrency,
              )
            : RetroactivePreviewDialog(
                currentBalance: currentBalance,
                simulatedBalance: simulatedBalance,
                currency: editingCurrency,
              ),
      );

      if (confirmed != true) {
        if (!mounted) return;
        if (isStrong) {
          NitidoSnackbar.warning(
            SnackbarParams(t.account.retroactive.strong_confirm_mismatch),
          );
        }
        return;
      }
    }

    Account accountToSubmit = Account(
      id: _accountToEdit?.id ?? generateUUID(),
      name: _nameController.text,
      displayOrder: stored?.displayOrder ?? 10,
      iniValue: iniValue,
      date: _openingDate,
      closingDate: _closeDate,
      trackedSince: _trackedSinceDate,
      type: _type,
      iconId: _icon.id,
      color: _color.toHex(),
      currency: _currency!,
      iban: _ibanController.text.isEmpty ? null : _ibanController.text,
      description: _textController.text.isEmpty ? null : _textController.text,
      swift: _swiftController.text.isEmpty ? null : _swiftController.text,
    );

    // Check for accounts with same names before continue:
    if (_accountToEdit == null || _accountToEdit.name != accountToSubmit.name) {
      final db = AppDB.instance;
      final query = db.select(db.accounts)
        ..addColumns([db.accounts.id.count()])
        ..where((tbl) => tbl.name.isValue(_nameController.text));

      if (await query.watchSingleOrNull().first != null) {
        NitidoSnackbar.error(
          SnackbarParams.fromError(
            t.account.form.already_exists,
            duration: const Duration(seconds: 6),
          ),
        );

        return;
      }
    }

    if (_accountToEdit != null) {
      await accountService.updateAccount(accountToSubmit);
    } else {
      await accountService.insertAccount(accountToSubmit);
    }

    // It could be the first account in that currency
    unawaited(RateRefreshService.instance.refreshIfNeeded());

    RouteUtils.popRoute();
  }

  /// The corrections of the balance are in the currency of the account, and of
  /// while it was open.
  Future<bool> _fitsCorrections(Account stored) async {
    final isSameCurrency = stored.currency.code == _currency!.code;
    if (isSameCurrency &&
        stored.date == _openingDate &&
        stored.closingDate == _closeDate) {
      return true;
    }

    final corrections = await BalanceCorrectionService.instance.watch([
      stored.id,
    ]).first;
    if (corrections.isEmpty) return true;

    final texts = t.account.balance_correction;
    final problem = !isSameCurrency
        ? texts.currency_locked
        : _openingDate.isAfter(corrections.first.date)
        ? texts.opening_after
        : (_closeDate?.isBefore(corrections.last.date) ?? false)
        ? texts.closing_before
        : null;
    if (problem == null) return true;

    NitidoSnackbar.warning(SnackbarParams(problem));
    return false;
  }

  /// Asks before turning an account with incomes or expenses into a savings
  /// one, because it changes where the account is displayed.
  Future<bool> _confirmChangeToSaving() async {
    if (_accountToEdit == null ||
        _accountToEdit.type == _type ||
        _type != AccountType.saving) {
      return true;
    }

    final count = await TransactionService.instance
        .countTransactions(
          filters: TransactionFilterSet(
            transactionTypes: [TransactionType.expense, TransactionType.income],
            accountsIDs: [_accountToEdit.id],
          ),
        )
        .first;

    if (count == 0) return true;
    if (!mounted) return false;

    final isConfirmed = await confirmDialog(
      context,
      dialogTitle: t.account.types.to_saving,
      contentParagraphs: [Text(t.account.types.to_saving_descr)],
      confirmationText: t.ui_actions.confirm,
      showCancelButton: true,
      icon: AccountType.saving.icon,
    );

    return isConfirmed == true && mounted;
  }

  /// Read only: what is written is the real balance of today, as a correction.
  Widget _buildBalance(Account account) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      InputDecorator(
        decoration: InputDecoration(labelText: t.account.form.current_balance),
        child: StreamBuilder(
          stream: _balance,
          builder: (context, snapshot) => snapshot.hasData
              ? CurrencyDisplayer(
                  amountToConvert: snapshot.data!,
                  currency: account.currency,
                )
              : const Text(''),
        ),
      ),
      if (canCorrectBalance(account))
        TextButton.icon(
          icon: const Icon(Icons.price_check_rounded),
          label: Text(t.account.balance_correction.title),
          onPressed: () => showBalanceCorrectionModal(context, account),
        ),
    ],
  );

  @override
  void initState() {
    super.initState();

    _accountToEdit = widget.account;

    if (_accountToEdit != null) {
      _fillForm();
    }

    CurrencyService.instance.ensureAndGetPreferredCurrency().first.then((
      value,
    ) {
      setState(() {
        if (widget.account == null) {
          _currency = value;
        }
      });
    });
  }

  void _fillForm() {
    if (_accountToEdit == null) return;

    final accountService = AccountService.instance;

    _nameController.text = _accountToEdit.name;
    _ibanController.text = _accountToEdit.iban ?? '';
    _swiftController.text = _accountToEdit.swift ?? '';
    _textController.text = _accountToEdit.description ?? '';

    _openingDate = _accountToEdit.date;
    _closeDate = _accountToEdit.closingDate;
    _trackedSinceDate = _accountToEdit.trackedSince;

    _type = _accountToEdit.type;

    _balance = accountService.getAccountMoney(account: _accountToEdit);

    // The color of the theme cannot be read yet
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _color = _accountToEdit.getComputedColor(context));
    });

    _icon = _accountToEdit.icon;

    CurrencyService.instance
        .getCurrencyByCode(_accountToEdit.currency.code)
        .first
        .then((value) {
          setState(() {
            _currency = value;
          });
        });

    setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    _textController.dispose();
    _ibanController.dispose();
    _swiftController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final pageTitle = widget.account != null
        ? t.account.form.edit
        : t.account.form.create;
    final footerButtons = [
      PersistentFooterButton(
        child: FilledButton.icon(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              submitForm();
            }
          },
          icon: const Icon(Icons.save),
          label: Text(pageTitle),
        ),
      ),
    ];

    return PageFramework(
      title: pageTitle,
      persistentFooterButtons: footerButtons,
      body: Builder(
        builder: (context) {
          if (widget.account != null && _accountToEdit == null) {
            return const LinearProgressIndicator();
          }

          final isDark = isAppInDarkBrightness(context);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconAndColorSelector(
                    iconSelectorModalSubtitle:
                        t.icon_selector.select_account_icon,
                    iconDisplayer: IconDisplayer(
                      supportedIcon: _icon,
                      size: 36,
                      isOutline: true,
                      outlineWidth: 1.5,
                      onTap: () {
                        showIconSelectorModal(
                          context,
                          IconSelectorModal(
                            preselectedIconID: _icon.id,
                            subtitle: t.icon_selector.select_account_icon,
                            onIconSelected: (selectedIcon) {
                              setState(() {
                                _icon = selectedIcon;
                              });
                            },
                          ),
                        );
                      },
                      mainColor: _color.lighten(
                        isDark ? IconDisplayer.darkLightenFactor : 0,
                      ),
                      secondaryColor: _color.lighten(
                        isDark ? 0 : IconDisplayer.darkLightenFactor,
                      ),
                      displayMode: IconDisplayMode.polygon,
                    ),
                    onDataChange: ((data) {
                      setState(() {
                        _icon = data.icon;
                        _color = data.color;
                      });
                    }),
                    data: (color: _color, icon: _icon),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: '${t.account.form.name} *',
                      hintText: 'Ex.: My account',
                    ),
                    validator: (value) =>
                        fieldValidator(value, isRequired: true),
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  if (_accountToEdit != null)
                    _buildBalance(_accountToEdit)
                  else
                    TextFormField(
                      controller: _balanceController,
                      decoration: InputDecoration(
                        labelText: '${t.account.form.initial_balance} *',
                        hintText: 'Ex.: 200',
                        suffixText: _currency?.symbol,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) => amountValidator(
                        value,
                        isRequired: true,
                        decimalPlaces: _currency?.decimalPlaces ?? 2,
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      textInputAction: TextInputAction.next,
                    ),
                  const SizedBox(height: 16),
                  ReadOnlyTextFormField(
                    displayValue: _currency != null
                        ? _currency!.name
                        : t.general.unspecified,
                    onTap: () {
                      if (_currency == null) return;

                      showCurrencySelectorModal(
                        context,
                        CurrencySelectorModal(
                          preselectedCurrency: _currency!,
                          onCurrencySelected: (newCurrency) {
                            setState(() {
                              _currency = newCurrency;
                            });
                          },
                        ),
                      );
                    },
                    decoration: InputDecoration(
                      labelText: t.currencies.currency,
                      suffixIcon: const Icon(Icons.arrow_drop_down),
                      prefixIcon: _currency != null
                          ? Container(
                              margin: const EdgeInsets.all(10),
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: SvgPicture.asset(
                                _currency!.currencyIconPath,
                                height: 25,
                                width: 25,
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_currency != null)
                    StreamBuilder(
                      stream: ExchangeRateService.instance
                          .calculateExchangeRateToPreferredCurrency(
                            fromCurrency: _currency!.code,
                          ),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting ||
                            snapshot.hasData) {
                          return Container();
                        } else {
                          return InlineInfoCard(
                            text: t.account.form.currency_not_found_warn,
                            mode: InlineInfoCardMode.warn,
                          );
                        }
                      },
                    ),
                  const SizedBox(height: 12),
                  AccountTypeSelector(
                    selectedType: _type,
                    onSelected: (newType) {
                      setState(() {
                        _type = newType;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  ShowMoreContentButton(
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        DateTimeFormField(
                          decoration: InputDecoration(
                            suffixIcon: const Icon(Icons.event),
                            labelText: '${t.account.date} *',
                          ),
                          initialDate: _openingDate,
                          dateFormat: DateFormat.yMMMd().add_jm(),
                          lastDate: _closeDate ?? DateTime.now(),
                          validator: (e) =>
                              e == null ? t.general.validations.required : null,
                          onDateSelected: (DateTime value) {
                            setState(() {
                              _openingDate = value;
                            });
                          },
                        ),
                        const SizedBox(height: 22),
                        if (_accountToEdit != null &&
                            _accountToEdit.isClosed) ...[
                          DateTimeFormField(
                            decoration: InputDecoration(
                              suffixIcon: const Icon(Icons.event),
                              labelText: t.account.close_date,
                            ),
                            initialDate: _closeDate,
                            firstDate: _openingDate,
                            lastDate: DateTime.now(),
                            dateFormat: DateFormat.yMMMd().add_jm(),
                            onDateSelected: (DateTime value) {
                              setState(() {
                                _closeDate = value;
                              });
                            },
                          ),
                          const SizedBox(height: 22),
                        ],
                        DateTimeFormField(
                          key: ValueKey(
                            'tracked-since-${_trackedSinceDate?.toIso8601String() ?? "null"}',
                          ),
                          decoration: InputDecoration(
                            suffixIcon: _trackedSinceDate != null
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    tooltip: t.account.retroactive.cancel,
                                    onPressed: () {
                                      setState(() {
                                        _trackedSinceDate = null;
                                      });
                                    },
                                  )
                                : const Icon(Icons.event),
                            labelText: t.account.form.tracked_since,
                            hintText: t.account.form.tracked_since_hint,
                            helperText: t.account.form.tracked_since_hint,
                          ),
                          initialDate: _trackedSinceDate,
                          firstDate: _openingDate,
                          lastDate: DateTime.now(),
                          dateFormat: DateFormat.yMMMd().add_jm(),
                          onDateSelected: (DateTime value) {
                            setState(() {
                              _trackedSinceDate = value;
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        InlineInfoCard(
                          text: t.account.form.tracked_since_info,
                          mode: InlineInfoCardMode.info,
                        ),
                        const SizedBox(height: 22),
                        TextFormField(
                          controller: _ibanController,
                          decoration: InputDecoration(
                            labelText: t.account.form.iban,
                          ),
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 22),
                        TextFormField(
                          controller: _swiftController,
                          decoration: InputDecoration(
                            labelText: t.account.form.swift,
                          ),
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 22),
                        TextFormField(
                          minLines: 2,
                          maxLines: 10,
                          controller: _textController,
                          decoration: InputDecoration(
                            labelText: t.account.form.notes,
                            hintText: t.account.form.notes_placeholder,
                            alignLabelWithHint: true,
                          ),
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 22),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
