import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';

import '../parsing.dart';
import '../secret_codes.dart';
import 'bank_profile.dart';
import 'bdv_sms_profile.dart';

/// Takes the data that it finds in the text of any bank: amount, type, reference,
/// counterparty and date. The confidence tells how much of it was there.
///
/// Texts without an amount, about failed payments or that only tell the balance
/// are not movements.
abstract final class MovementText {
  // ── Amount ─────────────────────────────────────────────────────────────────

  /// `Bs. 4.500,00`, `Bs 4.500`, `Bs.4,500.00`
  static final _amountVesRegex = RegExp(
    r'\bBs\.?\s*'
    '($amountPattern)',
    caseSensitive: false,
  );

  /// `$.300,00` (international card)
  static final _amountUsdRegex = RegExp(
    r'\$\.?\s*'
    '($amountPattern)',
  );

  /// `500,00 Bs`, `USD 20`: other banks
  static final _otherAmountRegexes = [
    (
      'VES',
      RegExp(
        '($amountPattern)\\s*(?:bs|bol[ií]vares)\\b',
        caseSensitive: false,
      ),
    ),
    (
      'USD',
      RegExp(
        '($amountPattern)\\s*(?:usdt?\\b|d[oó]lares\\b|\\\$)',
        caseSensitive: false,
      ),
    ),
    ('USD', RegExp('\\busdt?\\s*($amountPattern)', caseSensitive: false)),
  ];

  /// The amount that comes right after is the balance of the account
  static final _balanceRegex = RegExp(
    r'\b(?:nuevo saldo|saldo\s+(?:disponible|actual|final|restante|total|es|'
    r'queda)|disp\.?|disponible)'
    r'(?:\s+(?:actual|final|es|de|queda|en|tu|su|cuenta))*[\s:]*$',
    caseSensitive: false,
  );

  /// The amount that comes after may be a balance or a commission
  static final _doubtfulAmountRegex = RegExp(
    r'\b(?:saldo|comisi[oó]n)(?:\s+(?:es|de|queda|en|tu|su|cuenta))*[\s:]*$|'
    r'\bsaldo\s+disponible\b[^\d]*$',
    caseSensitive: false,
  );

  // ── Type ───────────────────────────────────────────────────────────────────

  static final _incomeKeywords = RegExp(
    r'recibid[oa]|abono|abonad[oa]|acreditad[oa]|acredit[oó]|'
    r'dep[oó]sito',
    caseSensitive: false,
  );

  /// The user is the one who receives, whatever the rest says ("Recibiste una
  /// transferencia realizada por...").
  static final _sureIncomeKeywords = RegExp(
    r'\brecibiste\b|\bhas recibido\b|\bte (?:han transferido|transfirieron)\b',
    caseSensitive: false,
  );

  static final _expenseKeywords = RegExp(
    r'realizad[oa]|realizaste|pago sin contacto|punto de venta|consumo|pago en linea',
    caseSensitive: false,
  );

  /// Only tell that something moved, not its direction
  static final _otherMovementKeywords = RegExp(
    r'\bcobr(?:o|ad[oa]|amos)\b|\brecarga|d[eé]bit(?:o|ad[oa])',
    caseSensitive: false,
  );

  static final _failedKeywords = RegExp(
    r'rechazad[oa]|fallid[oa]|denegad[oa]|insuficiente|no se pudo|'
    r'no (?:ha sido |fue |pudo ser )?(?:procesad[oa]|exitos[oa])',
    caseSensitive: false,
  );

  static final _reversalKeywords = RegExp(
    r'\brevers[oa]\b|reversad[oa]|devoluci[oó]n',
    caseSensitive: false,
  );

  // ── Reference (tried in order) ─────────────────────────────────────────────

  static final _refRegex = RegExp(
    r'(?:Ref:|n.mero de operaci.n)\s*(\d+)',
    caseSensitive: false,
  );

  /// Short number of the points of sale. The digits after "Tarjeta
  /// Internacional #" are the ones of the card, not a reference.
  static final _posRefRegex = RegExp(r'bajo el #(\d+)', caseSensitive: false);

  // ── Counterparty (tried in order) ──────────────────────────────────────────

  /// Name in CAPS followed by "por" — e.g. "de MARIA GOMEZ ... por"
  static final _counterpartyNameRegex = RegExp(
    r'de\s+([A-ZÁÉÍÓÚÑ][A-ZÁÉÍÓÚÑ\s]+?)\s+por',
    caseSensitive: true,
  );

  /// Phone number after "del" or "al" — e.g. "del 0412-0000005"
  static final _counterpartyPhoneRegex = RegExp(
    r'\b(?:del|al)\s+(\d{4}-\d{7})',
    caseSensitive: false,
  );

  // ── Date ───────────────────────────────────────────────────────────────────

  /// `en fecha[:] DD-MM-YY hora[:] HH:MM` or `el DD-MM-YY a las HH:MM`
  static final _dateRegex = RegExp(
    r'(?:en fecha:?|el)\s*(\d{2}-\d{2}-\d{2})\s*(?:hora:?|a las)\s*(\d{2}:\d{2})',
    caseSensitive: false,
  );

  static ParseResult parse(
    RawCaptureEvent event, {
    required String? accountId,
    required String parsedBySender,
    bool allowOtherAmounts = false,
  }) {
    final fullText = event.rawText;

    if (_failedKeywords.hasMatch(fullText)) {
      return ParseResult.failed(
        'La operación no se completó',
        understood: true,
      );
    }

    // The dollar sign is the most specific one
    var found =
        _findAmount(_amountUsdRegex, 'USD', fullText) ??
        _findAmount(_amountVesRegex, 'VES', fullText);
    final isAmountKnown = found != null;

    final isSureIncome = _sureIncomeKeywords.hasMatch(fullText);
    final hasIncome = isSureIncome || _incomeKeywords.hasMatch(fullText);
    final hasExpense = _expenseKeywords.hasMatch(fullText);

    // Something moved, so it is better to ask the user than to say nothing
    if (hasIncome || hasExpense || _otherMovementKeywords.hasMatch(fullText)) {
      found ??=
          _findAmount(_amountUsdRegex, 'USD', fullText, allowDoubtful: true) ??
          _findAmount(_amountVesRegex, 'VES', fullText, allowDoubtful: true);
    }
    if (allowOtherAmounts) {
      for (final (currency, regex) in _otherAmountRegexes) {
        found ??= _findAmount(regex, currency, fullText);
      }
    }
    final amount = found?.amount;

    if (found == null || amount == null || amount <= 0) {
      final onlyBalance = fullText.toLowerCase().contains('saldo');
      return ParseResult.failed(
        onlyBalance
            ? 'La notificación solo informa el saldo'
            : 'No se encontró monto (Bs. o \$.) en la notificación',
        understood: onlyBalance,
      );
    }

    final isReversal = _reversalKeywords.hasMatch(fullText);

    // What is reversed is normally a payment, so the money comes back
    final type = isReversal || isSureIncome || (hasIncome && !hasExpense)
        ? TransactionType.income
        : TransactionType.expense;
    final isTypeKnown =
        !isReversal && (isSureIncome || hasIncome != hasExpense);

    final posRef = _posRefRegex.firstMatch(fullText)?[1];
    final bankRef =
        _refRegex.firstMatch(fullText)?[1] ??
        (posRef != null ? '#$posRef' : null);

    final counterpartyName =
        _counterpartyNameRegex.firstMatch(fullText)?[1]?.trim() ??
        _counterpartyPhoneRegex.firstMatch(fullText)?[1];

    final dateMatch = _dateRegex.firstMatch(fullText);
    final date = dateMatch != null
        ? BdvSmsProfile.parseDate(dateMatch[1]!, dateMatch[2]!)
        : null;

    final double confidence;
    if (isReversal || !isAmountKnown) {
      confidence = 0.50;
    } else if (!isTypeKnown) {
      confidence = 0.70;
    } else {
      confidence = bankRef != null ? 0.95 : 0.85;
    }

    return ParseResult.parsed(
      TransactionProposal.newProposal(
        accountId: accountId,
        amount: amount,
        currencyId: found.currency,
        date: date ?? event.receivedAt,
        type: type,
        counterpartyName: counterpartyName,
        bankRef: bankRef,
        rawText: event.rawText,
        channel: event.channel,
        sender: event.sender,
        confidence: confidence,
        parsedBySender: parsedBySender,
      ),
    );
  }

  /// For a text that nobody could read: it is better to ask the user about it than
  /// to lose a movement.
  ///
  /// The advices about the passwords also have amounts, so those have to tell
  /// that something has been done.
  static TransactionProposal? guess(RawCaptureEvent event) {
    if (mayHaveSecret(event.rawText) && !tellsDoneMovement(event.rawText)) {
      return null;
    }
    final proposal = parse(
      event,
      accountId: null,
      parsedBySender: 'text_guess_v1',
      allowOtherAmounts: true,
    ).transaction;

    return proposal?.copyWith(confidence: 0.4);
  }

  static ({double? amount, String currency})? _findAmount(
    RegExp regex,
    String currency,
    String text, {
    bool allowDoubtful = false,
  }) {
    for (final match in regex.allMatches(text)) {
      final before = text.substring(0, match.start);
      if (_balanceRegex.hasMatch(before)) continue;
      if (!allowDoubtful && _doubtfulAmountRegex.hasMatch(before)) continue;

      return (amount: parseAmount(match[1]!), currency: currency);
    }
    return null;
  }
}
