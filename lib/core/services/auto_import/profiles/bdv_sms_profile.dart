import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';

import '../parsing.dart';
import 'bank_profile.dart';
import 'movement_text.dart';

/// Bank profile for Banco de Venezuela (BDV) SMS messages.
///
/// Parses transaction SMS sent from shortcodes `2661` and `2662`.
/// Currently supports:
/// - Pagomovil recibido (income)
///
/// Any other message with an amount is proposed with a low confidence. The ones
/// without it, or with a code, are rejected (returns `null`).
class BdvSmsProfile implements BankProfile {
  @override
  String get profileId => 'bdv_sms';

  @override
  String get bankName => 'Banco de Venezuela';

  @override
  String get accountMatchName => 'Banco de Venezuela';

  @override
  CaptureChannel get channel => CaptureChannel.sms;

  @override
  List<String> get knownSenders => const ['2661', '2662'];

  @override
  int get profileVersion => 1;

  /// Regex for "Pagomovil recibido" SMS messages.
  ///
  /// Matches patterns like:
  ///   Recibiste un PagomovilBDV por Bs.11.000,00 del 0412-0000001 Ref: 100000000001 en fecha: 10-03-26 hora: 08:15.
  ///   Recibiste un PagomovilBDV por Bs. 210,00 del 0412-0000002 Ref: 000000000002 en fecha 05-10-23 hora: 11:20
  ///
  /// Note: The `:` after "fecha" and "hora" is optional (some messages omit it).
  ///
  /// Groups: 1=amount, 2=counterpartyPhone, 3=bankRef, 4=date, 5=time
  static final _pagomovilRecibidoRegex = RegExp(
    r'Recibiste un PagomovilBDV por Bs\.\s*([\d.]+,\d{2})\s*del\s*([\d-]+)\s*Ref:\s*(\d+)\s*en fecha:?\s*([\d-]+)\s*hora:?\s*([\d:]+)',
    caseSensitive: false,
  );

  // TODO: agregar "pagomovil enviado" cuando se capturen fixtures reales
  // TODO: agregar "consumo TDC/TDD" cuando se capturen fixtures reales

  @override
  Future<TransactionProposal?> tryParse(
    RawCaptureEvent event, {
    required String? accountId,
  }) async {
    return (await tryParseWithDetails(event, accountId: accountId)).transaction;
  }

  @override
  Future<ParseResult> tryParseWithDetails(
    RawCaptureEvent event, {
    required String? accountId,
  }) async {
    // Try pagomovil recibido
    final match = _pagomovilRecibidoRegex.firstMatch(event.rawText);
    if (match != null) {
      final proposal = _parsePagomovilRecibido(match, event, accountId);
      if (proposal != null) {
        return ParseResult.parsed(proposal);
      }
    }

    final guess = MovementText.guess(event);
    if (guess != null) {
      return ParseResult.parsed(guess.copyWith(accountId: accountId));
    }

    // Likely an OTP / código / promoción
    return ParseResult.failed(
      'SMS no coincide con ningún patrón conocido (OTP/código/promo)',
    );
  }

  TransactionProposal? _parsePagomovilRecibido(
    RegExpMatch match,
    RawCaptureEvent event,
    String? accountId,
  ) {
    final amountStr = match.group(1)!;
    final counterpartyPhone = match.group(2)!;
    final bankRef = match.group(3)!;
    final dateStr = match.group(4)!;
    final timeStr = match.group(5)!;

    final amount = parseAmount(amountStr);
    if (amount == null) return null;

    final date = parseDate(dateStr, timeStr);
    if (date == null) return null;

    return TransactionProposal.newProposal(
      accountId: accountId,
      amount: amount,
      currencyId: 'VES',
      date: date,
      type: TransactionType.income,
      counterpartyName: counterpartyPhone,
      bankRef: bankRef,
      rawText: event.rawText,
      channel: CaptureChannel.sms,
      sender: event.sender,
      confidence: 0.95,
      parsedBySender: 'bdv_sms_v1_pagomovil_recibido',
    );
  }

  /// Parses a date string in `DD-MM-YY` format and time in `HH:MM` format.
  ///
  /// Assumes 2-digit years are in the 2000s (e.g. `26` -> `2026`).
  /// Returns `null` if parsing fails.
  static DateTime? parseDate(String date, String time) {
    try {
      final dateParts = date.split('-');
      if (dateParts.length != 3) return null;

      final day = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      var year = int.parse(dateParts[2]);

      // 2-digit year: assume 2000+
      if (year < 100) {
        year += 2000;
      }

      final timeParts = time.split(':');
      if (timeParts.length != 2) return null;

      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);

      final result = DateTime(year, month, day, hour, minute);

      // DateTime turns the 31st of February into a day of March
      final isValid =
          result.month == month && result.day == day && result.hour == hour;
      return isValid ? result : null;
    } catch (_) {
      return null;
    }
  }
}
