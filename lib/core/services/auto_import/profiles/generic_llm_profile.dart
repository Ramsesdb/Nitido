import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart' show DateUtils;
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/ai/ai_service.dart';
import 'package:nitido/core/services/auto_import/constants.dart';
import 'package:nitido/core/services/auto_import/parsing.dart';
import 'package:nitido/core/services/auto_import/supported_banks.dart';
import 'package:nitido/core/utils/logger.dart';

import 'bank_profile.dart';

/// Generic LLM-based bank profile used as a fallback when no regex profile
/// matches a notification from a known bank sender.
///
/// Sends the raw notification text to the Nexus AI service and attempts to
/// extract a [TransactionProposal] from the structured JSON response.
///
/// The model can make things up, so the amount, the date and the reference are
/// only used if they are written in the text.
///
/// This profile is never registered in [bankProfilesRegistry] — it is called
/// directly by the [CaptureOrchestrator] after the normal profile loop fails.
class GenericLlmProfile implements BankProfile {
  const GenericLlmProfile({this.completeOverride});

  /// For tests: allows injecting a mock LLM completion function.
  final Future<String?> Function(String systemPrompt, String userPrompt)?
  completeOverride;

  @override
  String get profileId => 'generic_llm';

  @override
  String get bankName => 'Parser Genérico (IA)';

  /// Not used — the orchestrator uses [resolvedBankName] from [ParseResult].
  @override
  String get accountMatchName => '';

  @override
  CaptureChannel get channel => CaptureChannel.notification;

  /// Not used — the orchestrator calls this profile directly after the loop.
  @override
  List<String> get knownSenders => const [];

  @override
  int get profileVersion => 1;

  static const String _systemPrompt = '''
Eres un extractor de datos de transacciones bancarias. Recibes el texto de una notificación push o SMS de un banco y debes retornar SOLO JSON válido sin markdown ni explicaciones.

Si el texto NO contiene una transacción monetaria (es un OTP, código de verificación, promoción, o mensaje informativo), retorna:
{"isTransaction":false}

Si SÍ contiene una transacción monetaria, retorna:
{"isTransaction":true,"amount":number,"currencyCode":"VES" o "USD" u otro ISO 4217,"type":"income" o "expense","counterpartyName":string o null,"bankRef":string o null,"bankName":string,"date":"YYYY-MM-DD" o null,"confidence":number}

Reglas:
- amount: siempre positivo, sin signo
- currencyCode: infiere del contexto (Bs. = VES, \$ = USD)
- type: "income" si recibes dinero, "expense" si lo envías o pagas
- bankRef: número de referencia, operación, o transacción si aparece
- date: fecha de la transacción en formato YYYY-MM-DD, null si no aparece
- confidence: tu confianza en la extracción, entre 0.0 y 1.0
''';

  @override
  Future<TransactionProposal?> tryParse(
    RawCaptureEvent event, {
    required String? accountId,
  }) async {
    final result = await tryParseWithDetails(event, accountId: accountId);
    return result.success ? result.transaction : null;
  }

  @override
  Future<ParseResult> tryParseWithDetails(
    RawCaptureEvent event, {
    required String? accountId,
  }) async {
    final senderHint = kPackageToDisplayName[event.sender] ?? event.sender;
    final userPrompt =
        'Banco: $senderHint\nFecha recepción: ${event.receivedAt.toIso8601String()}\nTexto: ${event.rawText}';

    String? rawJson;
    try {
      if (completeOverride != null) {
        rawJson = await completeOverride!(_systemPrompt, userPrompt);
      } else {
        rawJson = await AiService.instance
            .complete(
              messages: [
                {'role': 'system', 'content': _systemPrompt},
                {'role': 'user', 'content': userPrompt},
              ],
              temperature: 0.1,
              maxTokens: 256,
            )
            .timeout(
              kLlmCallTimeout,
              onTimeout: () {
                Logger.recordError(
                  TimeoutException(
                    'LLM call exceeded ${kLlmCallTimeout.inSeconds}s',
                  ),
                  StackTrace.current,
                  reason:
                      'package=${event.sender}, textLen=${event.rawText.length}',
                );
                return null;
              },
            );
      }
    } catch (e) {
      return ParseResult.failed('llm_unavailable: $e', canRetry: true);
    }

    if (rawJson == null || rawJson.isEmpty) {
      return ParseResult.failed('llm_unavailable', canRetry: true);
    }

    // Strip markdown code fences if present (some models wrap output in ```json)
    var cleaned = rawJson.trim();
    if (cleaned.startsWith('```')) {
      final firstNewline = cleaned.indexOf('\n');
      if (firstNewline != -1) {
        cleaned = cleaned.substring(firstNewline + 1);
      }
      if (cleaned.endsWith('```')) {
        cleaned = cleaned.substring(0, cleaned.length - 3).trimRight();
      }
    }

    Map<String, dynamic> json;
    try {
      json = jsonDecode(cleaned) as Map<String, dynamic>;
    } catch (e) {
      return ParseResult.failed('llm_invalid_response: $e');
    }

    if (json['isTransaction'] != true) {
      return ParseResult.failed('no es transacción', understood: true);
    }

    final amount = _readAmount(json['amount']);
    if (amount == null || amount <= 0) {
      return ParseResult.failed('amount inválido');
    }
    if (!textHasAmount(event.rawText, amount)) {
      return ParseResult.failed('el monto no aparece en la notificación');
    }

    final confidence = double.tryParse('${json['confidence']}') ?? 0.0;
    if (confidence < 0.4) {
      return ParseResult.failed('confianza muy baja ($confidence)');
    }

    final txType = switch (json['type']) {
      'income' => TransactionType.income,
      'expense' => TransactionType.expense,
      _ => null,
    };
    if (txType == null) {
      return ParseResult.failed('tipo desconocido (${json['type']})');
    }

    final currencyCode = _readCurrency(json['currencyCode']);
    if (currencyCode == null) {
      return ParseResult.failed('moneda desconocida (${json['currencyCode']})');
    }

    final bankRef = _readText(json['bankRef']);

    final proposal = TransactionProposal.newProposal(
      accountId: accountId,
      amount: amount,
      currencyId: currencyCode,
      date: _readDate(json['date'], event),
      type: txType,
      counterpartyName: _readText(json['counterpartyName']),
      bankRef: bankRef != null && event.rawText.contains(bankRef)
          ? bankRef
          : null,
      rawText: event.rawText,
      channel: event.channel,
      sender: event.sender,
      // Cap at 0.75 to distinguish from regex parsers (which score 0.85–0.95)
      confidence: confidence.clamp(0.0, 0.75),
      parsedBySender: 'generic_llm_v1',
    );

    return ParseResult.parsed(
      proposal,
      resolvedBankName: _readText(json['bankName']) ?? senderHint,
    );
  }

  static String? _readText(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty || text.toLowerCase() == 'null' ? null : text;
  }

  static double? _readAmount(Object? value) =>
      value is num ? value.toDouble() : parseAmount(value?.toString() ?? '');

  static String? _readCurrency(Object? value) {
    final code = _readText(value)?.toUpperCase().replaceAll('.', '');

    return switch (code) {
      null || 'BS' || 'BSS' || 'VEF' || 'VED' => 'VES',
      'USDT' || r'$' => 'USD',
      _ => RegExp(r'^[A-Z]{3}$').hasMatch(code) ? code : null,
    };
  }

  /// The date of the answer, if the text tells it. The time is never asked, so
  /// a movement of today has the time when the notification arrived.
  static DateTime _readDate(Object? value, RawCaptureEvent event) {
    final received = event.receivedAt;
    final date = DateTime.tryParse(_readText(value) ?? '');

    if (date == null ||
        DateUtils.isSameDay(date, received) ||
        date.isAfter(received) ||
        !_textHasDate(event.rawText, date)) {
      return received;
    }
    return DateTime(date.year, date.month, date.day);
  }

  static const _months = [
    ['ene', 'jan'],
    ['feb'],
    ['mar'],
    ['abr', 'apr'],
    ['may'],
    ['jun'],
    ['jul'],
    ['ago', 'aug'],
    ['sep'],
    ['oct'],
    ['nov'],
    ['dic', 'dec'],
  ];

  static bool _textHasDate(String text, DateTime date) {
    final day = '0?${date.day}';
    final month = '0?${date.month}';
    final monthName = '(?:${_months[date.month - 1].join('|')})[a-z]*';

    return RegExp(
      '(?<!\\d)(?:$day[-/.]$month(?!\\d)|$month[-/.]$day(?!\\d)|'
      '$day (?:de )?$monthName|$monthName\\.? $day(?!\\d))',
      caseSensitive: false,
    ).hasMatch(text);
  }
}
