import 'package:nitido/core/services/auto_import/parsing.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The amount typed or pasted in a field: `.` or `,` for the decimals, and it
/// may have thousands separators (`1.234,56`). Null when it is not an amount or
/// it has more than [decimalPlaces] decimals: it is never cut off in silence.
double? parseTypedAmount(
  String text, {
  int decimalPlaces = 2,
  bool allowNegative = false,
}) {
  var value = text.replaceAll(RegExp(r'\s'), '').replaceFirst('−', '-');
  final isNegative = value.startsWith('-');
  if (isNegative) {
    if (!allowNegative) return null;
    value = value.substring(1);
  }

  // `12,` while it is being typed, and `,5`
  value = value.replaceFirst(RegExp(r'[.,]$'), '');
  if (value.startsWith(RegExp('[.,]'))) value = '0$value';

  // With three decimals or more, a lone separator is never of thousands
  final amount = decimalPlaces >= 3 && RegExp(r'^\d+[.,]\d+$').hasMatch(value)
      ? double.parse(value.replaceFirst(',', '.'))
      : parseAmount(value);

  if (amount == null ||
      double.parse(amount.toStringAsFixed(decimalPlaces)) != amount) {
    return null;
  }

  return isNegative ? -amount : amount;
}

/// [parseTypedAmount] of a field filled with [saved]: left as it was written, it
/// is kept exactly, even with more decimals than the currency.
double? parseEditedAmount(
  String text,
  double? saved, {
  required int decimalPlaces,
  bool allowNegative = false,
}) => saved != null && text == formatDecimalsForField(saved, decimalPlaces)
    ? saved
    : parseTypedAmount(
        text,
        decimalPlaces: decimalPlaces,
        allowNegative: allowNegative,
      );

/// Validator of the fields read with [parseTypedAmount].
String? amountValidator(
  String? value, {
  bool isRequired = false,
  int decimalPlaces = 2,
  bool allowNegative = false,
}) {
  if (value == null || value.isEmpty) {
    return isRequired ? t.general.validations.required : null;
  }
  double? parse(int decimals) => parseTypedAmount(
    value,
    decimalPlaces: decimals,
    allowNegative: allowNegative,
  );
  if (parse(decimalPlaces) != null) return null;

  return parse(20) == null
      ? t.general.validations.invalid_number
      : t.general.validations.max_decimals(x: decimalPlaces);
}

/// Text for a number field that accepts up to [decimalPlaces] decimals.
String formatDecimalsForField(double value, int decimalPlaces) {
  final text = value.toStringAsFixed(decimalPlaces);

  return text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
}

enum ValidatorType { text, int }

String? fieldValidator(
  String? value, {
  bool isRequired = false,
  ValidatorType validator = ValidatorType.text,
}) {
  if (!isRequired && (value == null || value.isEmpty)) {
    // If the field is not required and is empty, we don't return any error
    return null;
  } else if (value == null || value.isEmpty) {
    return t.general.validations.required;
  }

  if (validator == ValidatorType.int && (double.tryParse(value) == null)) {
    if (value.contains(',')) {
      return 'Character "," is not valid. Split the decimal part by a "."';
    }

    if (validator == ValidatorType.int && int.tryParse(value) == null) {
      return 'Please enter an integer number';
    }

    return 'Please enter a valid number';
  }

  if (validator == ValidatorType.int && int.tryParse(value) == null) {
    return 'Please enter a valid number';
  }

  return null;
}
