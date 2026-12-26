/// The passwords and one-time codes of the banks are never saved, even in the
/// queue of Android: `SecretCodes.kt` has the same patterns.
///
/// A payment that is not saved is lost, so a text is only dropped when it gives a
/// code. That it says "no compartas tu clave" is not enough.
library;

import 'package:flutter/foundation.dart';

/// What announces a code. The "código de operación" and others alike are data of
/// a payment, and an authorization number is only one when it comes right after.
const _word =
    r'(?<![a-zà-ÿ])(?:claves?|otp|tokens?|contrase[ñn]as?|passwords?|'
    r'passcodes?|pin|n[uú]mero secreto|verification code|(?:c[oó]digos?|'
    r'codes?)(?!\s+(?:de |del )?(?:la |tu |su )?(?:(?:operaci[oó]n|'
    r'transacci[oó]n|referencia|ref|aprobaci[oó]n|comercio|cliente|'
    r'afiliad[oa]|agencia|terminal|producto|cuenta|movimiento|rastreo|'
    r'barras|postal)(?![a-zà-ÿ])|(?:autorizaci[oó]n|banco)[\s:#]*\d)))(?![a-zà-ÿ])';

/// From 4 to 8 digits that are not part of an amount, a date, a phone or the
/// identity document of someone.
const _code =
    r'(?<![\d.,/]|[\dvjg]-)(?:\d{4,8}|\d{3}[ -]\d{3})(?![\d/]|[.,-]\d)';

/// The start of an amount.
const _money = r'(?<![a-zà-ÿ])(?:bs\.?s?|usd|ves|\$)\.?\s*\d';

/// The number that comes after is another one.
const _otherData =
    r'(?<![a-zà-ÿ])(?:ref(?:erencia)?(?![a-zà-ÿ])|nro|n[uú]m(?:ero)?\.? de|'
    r'rif|c[eé]dula|terminad[oa])|#|[.!?]\s';

/// What can be between the word and its code: other text, amounts, dates or
/// phones, but not the end of the sentence.
const _gap =
    r'(?:'
    '$_money'
    r'[\d.,]*|(?<!\d)\d{1,3}(?!\d)|[-/]\d{4}(?!\d)|0\d{3}-\d{7}|\d{9,}|(?!'
    '$_money'
    r'|'
    '$_otherData'
    r')[^\d]){0,80}?';

/// Each one has three groups, and the code is the second one.
@visibleForTesting
const codePatterns = [
  r'('
      '$_word'
      '$_gap'
      r')('
      '$_code'
      r')()',
  r'()('
      '$_code'
      r')(\s*(?:es|is|como|as)\s+(?:[^\s\d.]+\s+){0,3}?'
      '$_word'
      r')',
  r'()('
      '$_code'
      r')(\s+(?:para|to)\s+(?:autorizar|confirmar|verificar|completar|validar|'
      r'authorize|confirm|verify|complete)(?![a-zà-ÿ]))',
  r'((?<![a-zà-ÿ])(?:usa|use|ingresa|introduce|utiliza)\s+(?:el |la )?)('
      '$_code'
      r')(\s+(?:para|como|en (?:tu|su|la|el))(?![a-zà-ÿ]))',
];

/// The money has already moved.
@visibleForTesting
const doneMovementPattern =
    r'(?:(?<![a-zà-ÿ])(?<!no )(?:recibiste|has recibido|te transfirieron|'
    r'pagaste|enviaste|transferiste|retiraste|realizaste|hiciste|(?:recibid|'
    r'realizad|abonad|acreditad|debitad|aprobad|procesad|efectuad|'
    r'exitos)[oa]s?|se (?:acredit|abon|debit|cobr)[oó])|'
    r'(?:^|\n)(?:compra|consumo|pago|retiro|transferencia) por)(?![a-zà-ÿ])';

final _codes = [
  for (final pattern in codePatterns) RegExp(pattern, caseSensitive: false),
];
final _doneMovement = RegExp(doneMovementPattern, caseSensitive: false);

/// Accents written as a character of their own, and characters without width.
final _invisible = RegExp('[\u0300-\u036f\u200b-\u200f\u2060\ufeff]');

String withoutInvisible(String text) => text.replaceAll(_invisible, '');

/// Whether [text] tells about a movement that has already been done.
bool tellsDoneMovement(String text) =>
    _doneMovement.hasMatch(withoutInvisible(text));

/// The [text] with its codes hidden, or null if it is only to give a code.
String? withoutCodes(String text) {
  final clean = withoutInvisible(text);
  var result = clean;
  for (final code in _codes) {
    result = result.replaceAllMapped(code, (m) => '${m[1]}****${m[3]}');
  }

  if (result == clean) return text;
  return _doneMovement.hasMatch(clean) ? result : null;
}
