import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/services/currency/currency_service.dart';
import 'package:nitido/core/database/services/exchange-rate/exchange_rate_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/models/currency/currency.dart';
import 'package:nitido/core/models/exchange-rate/exchange_rate.dart';
import 'package:nitido/core/presentation/animations/animated_expanded.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/presentation/widgets/bottom_sheet_footer.dart';
import 'package:nitido/core/presentation/widgets/currency_selector_modal.dart';
import 'package:nitido/core/presentation/widgets/form_fields/date_field.dart';
import 'package:nitido/core/presentation/widgets/form_fields/date_form_field.dart';
import 'package:nitido/core/presentation/widgets/inline_info_card.dart';
import 'package:nitido/core/presentation/widgets/modal_container.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/core/utils/constants.dart';
import 'package:nitido/core/utils/text_field_utils.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Asks the user for an exchange rate and saves it. Returns whether it was
/// saved.
///
/// [initialRate] is how much one [currency] unit is worth in the preferred one.
Future<bool> addExchangeRate(
  BuildContext context, {
  Currency? currency,
  double? initialRate,
}) async {
  final t = Translations.of(context);

  final rate = await showExchangeRateFormDialog(
    context,
    ExchangeRateFormDialog(currency: currency, initialRate: initialRate),
  );

  if (rate == null) return false;

  try {
    await ExchangeRateService.instance.saveManualRate(rate);
  } on MissingBaseRateException catch (e) {
    NitidoSnackbar.error(
      SnackbarParams(
        t.currencies.exchange_rate_form.missing_base_rate(
          currency: e.currencyCode,
        ),
      ),
    );

    return false;
  }

  NitidoSnackbar.success(
    SnackbarParams(t.currencies.exchange_rate_form.add_success),
  );

  return true;
}

/// Returns the rate that the user types, without saving it.
Future<ExchangeRate?> showExchangeRateFormDialog(
  BuildContext context,
  ExchangeRateFormDialog dialog,
) {
  return showModalBottomSheet<ExchangeRate>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => dialog,
  );
}

class ExchangeRateFormDialog extends StatefulWidget {
  const ExchangeRateFormDialog({
    super.key,
    this.currency,
    this.exchangeRateToEdit,
    this.initialRate,
  }) : assert(
         currency == null || exchangeRateToEdit == null,
         'You cannot provide both a currency and an exchange rate to edit',
       );

  final Currency? currency;
  final ExchangeRate? exchangeRateToEdit;

  /// Rate to suggest: how much one [currency] unit is worth in the preferred
  /// one.
  final double? initialRate;

  @override
  State<ExchangeRateFormDialog> createState() => _ExchangeRateFormDialogState();
}

class _ExchangeRateFormDialogState extends State<ExchangeRateFormDialog> {
  final _formKey = GlobalKey<FormState>();

  final rateController = TextEditingController();

  /// What [rateController] had before the user touched it.
  String _suggestedText = '';

  late DateTime date = widget.exchangeRateToEdit?.date ?? DateTime.now();

  Currency? _currency;

  Currency? userPreferredCurrency;

  /// The current rate of the currency: how much it is worth in the preferred
  /// one.
  double? _lastRate;

  /// Whether the user types how many units of the currency the preferred one is
  /// worth. For bolivars it is a lot easier to type 1 USD = 500 VES than
  /// 1 VES = 0.002 USD.
  bool _isInverted = false;

  bool get isEditMode => widget.exchangeRateToEdit != null;

  bool get _canChangeCurrency => !isEditMode && widget.currency == null;

  @override
  void initState() {
    super.initState();

    _currency = isEditMode
        ? Currency.fromDB(currencyInDB: widget.exchangeRateToEdit!.currency)
        : widget.currency;

    CurrencyService.instance.ensureAndGetPreferredCurrency().first.then((
      value,
    ) {
      userPreferredCurrency = value;
      return _onCurrencyChanged();
    });
  }

  @override
  void dispose() {
    rateController.dispose();
    super.dispose();
  }

  Future<void> _onCurrencyChanged() async {
    final currency = _currency;

    final lastRate = currency == null
        ? null
        : await ExchangeRateService.instance
              .calculateExchangeRateToPreferredCurrency(
                fromCurrency: currency.code,
              )
              .first;

    if (!mounted || currency != _currency) return;

    final suggestedRate =
        widget.exchangeRateToEdit?.exchangeRate ?? widget.initialRate;

    setState(() {
      _lastRate = lastRate;
      _isInverted = isEasierInverted(
        suggestedRate ?? lastRate,
        from: currency?.code ?? '',
      );

      if (suggestedRate != null) _suggest(suggestedRate);
    });
  }

  void _suggest(double rate) {
    _suggestedText = formatDecimalsForField(
      _isInverted ? 1 / rate : rate,
      _maxDecimals,
    );
    rateController.text = _suggestedText;
  }

  static const _maxDecimals = 6;

  /// How much one unit of the currency is worth in the preferred one, from what
  /// the user has typed.
  double? get _typedRate {
    final value = double.tryParse(rateController.text);
    if (value == null || value <= 0) return null;

    return _isInverted ? 1 / value : value;
  }

  /// A rate that is many times the last one is most likely upside down, or has
  /// a digit more.
  bool get _isUnusualRate {
    final typedRate = _typedRate;
    final lastRate = _lastRate;
    if (typedRate == null || lastRate == null) return false;

    return typedRate > lastRate * 3 || typedRate < lastRate / 3;
  }

  void _swapCurrencies() => setState(() {
    final suggestedRate = rateController.text == _suggestedText
        ? _typedRate
        : null;

    _isInverted = !_isInverted;

    // What the user has typed stays: they notice that it is upside down when
    // they have already done it
    if (suggestedRate != null) _suggest(suggestedRate);
  });

  void onSubmitted() {
    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();

    // When it was not touched, do not lose the decimals that are not displayed
    final untouchedRate = isEditMode && rateController.text == _suggestedText
        ? widget.exchangeRateToEdit!.exchangeRate
        : null;

    RouteUtils.popRoute(
      ExchangeRate(
        id: widget.exchangeRateToEdit?.id ?? generateUUID(),
        currency: _currency!,
        date: date,
        exchangeRate: untouchedRate ?? _typedRate!,
        source: RateSource.manual.dbValue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    final currencyCode = _currency?.code;
    final preferredCode = userPreferredCurrency?.code;
    final areDifferent =
        currencyCode != null &&
        preferredCode != null &&
        currencyCode != preferredCode;

    final lastRateText = areDifferent && _lastRate != null
        ? formatRate(_lastRate!, from: currencyCode, to: preferredCode)
        : null;

    return ModalContainer(
      title: isEditMode
          ? t.currencies.exchange_rate_form.edit
          : t.currencies.exchange_rate_form.add,
      footer: BottomSheetFooter(onSaved: () => onSubmitted()),
      bodyPadding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      body: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: ValueKey(currencyCode),
              initialValue: _currency?.name ?? t.general.unspecified,
              readOnly: true,
              mouseCursor: _canChangeCurrency
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              validator: (value) {
                if (_currency == null) {
                  return t.currencies.exchange_rate_form.specify_a_currency;
                } else if (currencyCode == preferredCode) {
                  return t
                      .currencies
                      .exchange_rate_form
                      .equal_to_preferred_warn;
                }

                return null;
              },
              onTap: () {
                showCurrencySelectorModal(
                  context,
                  CurrencySelectorModal(
                    preselectedCurrency: _currency,
                    onCurrencySelected: (newCurrency) {
                      setState(() {
                        _currency = newCurrency;
                        _lastRate = null;
                      });
                      unawaited(_onCurrencyChanged());
                    },
                  ),
                );
              },
              decoration: InputDecoration(
                labelText: t.currencies.currency,
                enabled: _canChangeCurrency,
                suffixIcon: const Icon(Icons.arrow_drop_down),
                prefixIcon: _currency != null
                    ? Opacity(
                        opacity: _canChangeCurrency ? 1.0 : 0.5,
                        child: Container(
                          margin: const EdgeInsets.all(10),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: _currency!.displayFlagIcon(size: 25),
                          ),
                        ),
                      )
                    : Container(
                        margin: const EdgeInsets.all(10),
                        child: Icon(
                          Icons.circle,
                          size: 25,
                          color: Theme.of(
                            context,
                          ).inputDecorationTheme.fillColor?.darken(0.2),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 22),
            DateTimeFormField(
              enabled: !isEditMode,
              decoration: InputDecoration(
                labelText: '${t.general.time.date} *',
              ),
              mode: DateTimeFieldPickerMode.date,
              initialDate: date,
              dateFormat: date.year == currentYear
                  ? DateFormat.MMMMd()
                  : DateFormat.yMMMd(),
              validator: (e) =>
                  e == null ? t.general.validations.required : null,
              onDateSelected: (DateTime value) {
                setState(() {
                  date = value;
                });
              },
            ),
            const SizedBox(height: 22),
            TextFormField(
              controller: rateController,
              validator: (value) =>
                  fieldValidator(
                    value,
                    validator: ValidatorType.double,
                    isRequired: true,
                  ) ??
                  (_typedRate == null ? t.general.validations.positive : null),
              onChanged: (value) {
                setState(() {});
              },
              autovalidateMode: AutovalidateMode.onUserInteraction,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: decimalDigitFormatter(_maxDecimals),
              decoration: InputDecoration(
                labelText: '${t.currencies.exchange_rate} *',
                floatingLabelBehavior: FloatingLabelBehavior.always,
                prefixText: areDifferent
                    ? '1 ${_isInverted ? preferredCode : currencyCode} = '
                    : null,
                suffixText: areDifferent
                    ? (_isInverted ? currencyCode : preferredCode)
                    : null,
                suffixIcon: areDifferent
                    ? IconButton(
                        icon: const Icon(Icons.swap_horiz_rounded),
                        tooltip:
                            t.currencies.exchange_rate_form.swap_currencies,
                        onPressed: _swapCurrencies,
                      )
                    : null,
                helperText: lastRateText != null
                    ? t.currencies.exchange_rate_form.last_known(
                        rate: lastRateText,
                      )
                    : null,
              ),
            ),
            AnimatedExpanded(
              expand: lastRateText != null && _isUnusualRate,
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: InlineInfoCard(
                  text: t.currencies.exchange_rate_form.unusual_rate_warn(
                    rate: lastRateText ?? '',
                  ),
                  mode: InlineInfoCardMode.warn,
                ),
              ),
            ),
            if (_currency != null)
              StreamBuilder(
                stream: ExchangeRateService.instance.hasManualRate(
                  _currency!.code,
                  date,
                ),
                initialData: false,
                builder: (context, snapshot) {
                  final hasAlreadyAnRate = snapshot.hasData && snapshot.data!;

                  return AnimatedExpanded(
                    expand: hasAlreadyAnRate && !isEditMode,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: InlineInfoCard(
                        text: t
                            .currencies
                            .exchange_rate_form
                            .override_existing_warn,
                        mode: InlineInfoCardMode.info,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
