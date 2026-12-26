/// Helpers shared by the parsers of bank messages.
library;

/// One amount as written by a bank, in the Venezuelan (`1.234,56`) or in the
/// American (`1,234.56`) format, with or without decimals.
const amountPattern = r'\d+(?:[.,]\d+)*(?![.,]?\d)';

final _amountRegex = RegExp('^$amountPattern\$');

/// Reads an amount written in any of the formats of [amountPattern].
///
/// With both separators, the last one is the decimal one. With a single kind of
/// separator, groups of three digits are thousands (`5.000` are five thousand).
double? parseAmount(String text) {
  final value = text.trim();
  if (!_amountRegex.hasMatch(value)) return null;

  final lastSeparator = value.lastIndexOf(RegExp('[.,]'));
  if (lastSeparator < 0) return double.parse(value);

  final separator = value[lastSeparator];
  final other = separator == '.' ? ',' : '.';
  final groups = value.split(separator);

  final isDecimal =
      groups.length == 2 &&
      (value.contains(other) ||
          groups.last.length != 3 ||
          groups.first == '0' ||
          groups.first.length > 3);

  final integerPart = isDecimal ? groups.first : value;
  final thousands = integerPart.split(RegExp('[.,]')).skip(1);
  if (thousands.any((group) => group.length != 3)) return null;

  final digits = integerPart.replaceAll(RegExp('[.,]'), '');
  return double.parse(isDecimal ? '$digits.${groups.last}' : digits);
}

/// Whether [amount] is one of the amounts written in [text].
bool textHasAmount(String text, double amount) =>
    RegExp(amountPattern).allMatches(text).any((match) {
      final value = parseAmount(match[0]!);
      return value != null && (value - amount).abs() < 0.005;
    });

/// The code can be next to the word (`OTP123456`), so only another letter makes
/// it a different one (`pintura`).
final _secretWords = RegExp(
  r'(?<![a-zà-ÿ])(?:claves?|c[oó]digos?|codes?|otp|tokens?|verificaci[oó]n|'
  r'verification|contrase[ñn]as?|passwords?|pin|passcode|vinculaci[oó]n|'
  r'secret[oa]s?|autorizar|confirmar (?:tu|su|esta|la|el)|'
  r"no (?:l[oa]s? )?compart[a-zà-ÿ]+|(?:do not|don't) share)"
  r'(?![a-zà-ÿ])',
  caseSensitive: false,
);

/// Accents written as a character of their own, and characters without width.
final _invisible = RegExp('[\u0300-\u036f\u200b-\u200f\u2060\ufeff]');

final _money = RegExp(
  r'(?:\bbs\.?s?|\$|€|\b(?:ves|usd|usdt|eur|bol[ií]vares|d[oó]lares)\b)',
  caseSensitive: false,
);

/// Whether [text] may carry a one-time code or a password. Those texts never
/// leave the phone.
bool mayHaveSecret(String text) =>
    _secretWords.hasMatch(text.replaceAll(_invisible, ''));

/// Whether [text] can be sent to the AI to look for a movement: it talks about
/// money and it has nothing that looks like a code.
bool canBeSentToAi(String text) =>
    _money.hasMatch(text) &&
    RegExp(r'\d').hasMatch(text) &&
    !mayHaveSecret(text);
