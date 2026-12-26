import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';

import '../parsing.dart';
import 'bank_profile.dart';
import 'bdv_sms_profile.dart';

/// Package name candidates for the BDV mobile app on Android.
const List<String> _bdvPackageCandidates = ['com.bancodevenezuela.bdvdigital'];

/// Bank profile for Banco de Venezuela (BDV) push notifications.
///
/// It does not look for an exact title: it takes the data that it finds in any
/// notification of the app (amount, type, reference, counterparty, date), and
/// the confidence tells how much of it was there.
///
/// Notifications without an amount, about failed payments or that only tell the
/// balance are not movements.
class BdvNotifProfile implements BankProfile {
  @override
  String get profileId => 'bdv_notif';

  @override
  String get bankName => 'Banco de Venezuela';

  @override
  String get accountMatchName => 'Banco de Venezuela';

  @override
  CaptureChannel get channel => CaptureChannel.notification;

  @override
  List<String> get knownSenders => _bdvPackageCandidates;

  @override
  int get profileVersion => 2;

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
    r'recibid[oa]|recibiste|abono|abonad[oa]|acreditad[oa]|acredit[oó]|'
    r'dep[oó]sito|te transfirieron',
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

  @override
  Future<TransactionProposal?> tryParse(
    RawCaptureEvent event, {
    required String? accountId,
  }) async {
    final result = await tryParseWithDetails(event, accountId: accountId);
    return result.transaction;
  }

  @override
  Future<ParseResult> tryParseWithDetails(
    RawCaptureEvent event, {
    required String? accountId,
  }) async {
    final rawText = event.rawText;
    final newlineIdx = rawText.indexOf('\n');
    if (newlineIdx < 0) {
      return ParseResult.failed('Notificación sin cuerpo (solo título)');
    }

    final title = rawText.substring(0, newlineIdx).trim();
    final body = rawText.substring(newlineIdx + 1).trim();

    if (body.isEmpty) {
      return ParseResult.failed('Cuerpo de la notificación vacío');
    }

    final fullText = '$title\n$body';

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

    final hasIncome = _incomeKeywords.hasMatch(fullText);
    final hasExpense = _expenseKeywords.hasMatch(fullText);

    // Something moved, so it is better to ask the user than to say nothing
    if (hasIncome || hasExpense || _otherMovementKeywords.hasMatch(fullText)) {
      found ??=
          _findAmount(_amountUsdRegex, 'USD', fullText, allowDoubtful: true) ??
          _findAmount(_amountVesRegex, 'VES', fullText, allowDoubtful: true);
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
    final type = isReversal || (hasIncome && !hasExpense)
        ? TransactionType.income
        : TransactionType.expense;
    final isTypeKnown = !isReversal && hasIncome != hasExpense;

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
        channel: CaptureChannel.notification,
        sender: event.sender,
        confidence: confidence,
        parsedBySender: 'bdv_notif_v2_dynamic',
      ),
    );
  }

  ({double? amount, String currency})? _findAmount(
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
