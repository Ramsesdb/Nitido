import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show debugPrint, listEquals;
import 'package:flutter/material.dart' show DateUtils;
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/ai/ai_credentials_store.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';
import 'package:nitido/core/services/ai/nexus_ai_service.dart';
import 'package:nitido/core/services/statement_import/models/extracted_row.dart';
import 'package:nitido/core/utils/printed_values.dart';
import 'package:nitido/core/utils/uuid.dart';

typedef StatementMultimodalCompleteFn =
    Future<String?> Function({
      required String systemPrompt,
      required String userPrompt,
      required String imageBase64,
      double temperature,
      int maxTokens,
    });

const String _systemPrompt =
    'Eres un extractor de movimientos bancarios venezolanos (BDV principalmente).\n'
    'Tu ÚNICA salida es un JSON válido. Sin markdown, sin texto alrededor.\n'
    'Schema:\n'
    '{\n'
    '  "transactions": [\n'
    '    {\n'
    '      "amount": number,\n'
    '      "kind": "income" | "expense" | "fee",\n'
    '      "date_hint": "HOY" | "AYER" | "YYYY-MM-DD",\n'
    '      "time_hint": "HH:MM AM" | "HH:MM PM" | null,\n'
    '      "description": string,\n'
    '      "confidence": number\n'
    '    }\n'
    '  ],\n'
    '  "more": boolean\n'
    '}\n'
    'Reglas:\n'
    '- kind="fee" si descripción contiene "comisión", "cobro comisión", "cargo".\n'
    '- kind="income" si icono es ► (derecha) y/o color verde.\n'
    '- kind="expense" en otros casos con signo negativo.\n'
    '- amount es un número JSON sin separador de miles: 1.234,56 es 1234.56.\n'
    '- Los estados de cuenta usan día/mes/año. Si a una fecha le falta el año, usa la más reciente que no sea posterior al día de la captura.\n'
    '- Usa null en date_hint si no puedes leer la fecha. No la inventes.\n'
    '- Devuelve todos los movimientos en el orden en que aparecen, también los repetidos.\n'
    '- "more" es true si quedan movimientos por devolver después del último.\n'
    '- Devuelve un array vacío si no detectas movimientos.';

const String _strictPrompt =
    'Tu respuesta anterior no fue JSON válido. Devuelve SOLO el JSON con el schema indicado. Sin texto, sin markdown, sin explicaciones.';

/// Long statements are asked in parts, so each answer fits in the tokens and in
/// the time that the AI has for it
const int _rowsPerAnswer = 15;
const int _maxAnswers = 20;
const int _maxTokens = 4096;
const Duration _answerTimeout = Duration(seconds: 60);

class StatementExtractorException implements Exception {
  const StatementExtractorException(this.message);
  final String message;
  @override
  String toString() => 'StatementExtractorException: $message';
}

/// The statement can not be read because the user has the AI off, or because
/// the key of the only provider that can read images is missing.
class StatementAiUnavailableException extends StatementExtractorException {
  const StatementAiUnavailableException() : super('ai_unavailable');
}

class StatementExtractorService {
  StatementExtractorService({StatementMultimodalCompleteFn? multimodalComplete})
    : _multimodalComplete =
          multimodalComplete ?? NexusAiService.instance.completeMultimodal,
      _needsKey = multimodalComplete == null;

  final StatementMultimodalCompleteFn _multimodalComplete;
  final bool _needsKey;

  static bool get _isAiEnabled =>
      appStateSettings[SettingKey.nexusAiEnabled] == '1';

  /// Whether the AI is on and has what it needs to read a statement
  static Future<bool> isAvailable() async {
    if (!_isAiEnabled) return false;

    final credentials = await AiCredentialsStore.instance.loadCredentials(
      AiProviderType.nexus,
    );

    return credentials != null && credentials.apiKey.isNotEmpty;
  }

  /// Sends the image to the AI and returns the movements that it has.
  ///
  /// [onIncomplete] is called when some movements may be missing, and
  /// [onRepeated] with the number of the ones that were left out because the AI
  /// seems to have returned them twice. Nothing else is sent once [isCancelled]
  /// returns true.
  Future<List<ExtractedRow>> extractFromImage({
    required String imageBase64,
    required DateTime pivotDate,
    void Function()? onIncomplete,
    void Function(int count)? onRepeated,
    bool Function()? isCancelled,
  }) async {
    if (_needsKey ? !await isAvailable() : !_isAiEnabled) {
      throw const StatementAiUnavailableException();
    }

    final rawRows = <dynamic>[];
    var repeated = 0;
    var rowsPerAnswer = _rowsPerAnswer;
    var isComplete = false;

    for (var i = 0; i < _maxAnswers && !isComplete; i++) {
      if (isCancelled?.call() ?? false) return const [];

      final _Answer? answer;
      try {
        answer = await _ask(
          imageBase64: imageBase64,
          pivotDate: pivotDate,
          previousRows: rawRows,
          limit: rowsPerAnswer,
        );
      } on TimeoutException {
        if (rowsPerAnswer == _rowsPerAnswer) {
          // It could be too much text to write in time
          rowsPerAnswer = _rowsPerAnswer ~/ 2;
          continue;
        }
        if (rawRows.isEmpty) rethrow;
        break;
      }

      if (answer == null) {
        if (rawRows.isNotEmpty) break;

        throw const StatementExtractorException(
          'No se pudo interpretar la respuesta del modelo tras 2 intentos.',
        );
      }

      final overlap = _findOverlap(rawRows, answer.rows, pivotDate);
      final newRows = answer.rows.sublist(overlap.length);

      // Instead of going on, it has started again
      if (newRows.isEmpty && overlap.isRestart) break;

      repeated += overlap.length;
      rawRows.addAll(newRows);
      isComplete =
          !answer.isCut &&
          !(answer.hasMore ?? answer.rows.length == rowsPerAnswer);

      if (newRows.isEmpty) break;
    }

    final rows = [for (final raw in rawRows) ?_mapRow(raw, pivotDate)];
    if (!isComplete || rows.length < rawRows.length) onIncomplete?.call();
    if (repeated > 0) onRepeated?.call(repeated);

    return rows;
  }

  Future<_Answer?> _ask({
    required String imageBase64,
    required DateTime pivotDate,
    required List<dynamic> previousRows,
    required int limit,
  }) async {
    final day = pivotDate.toIso8601String().substring(0, 10);
    final prompt = [
      'Extrae los movimientos de este estado de cuenta. '
          'La captura es del día $day.',
      if (previousRows.isEmpty)
        'Devuelve como máximo los primeros $limit movimientos.'
      else
        'Ya devolviste los primeros ${previousRows.length} movimientos. '
            'El último fue ${jsonEncode(previousRows.last)}. '
            'Devuelve como máximo los $limit siguientes, sin repetir los anteriores.',
    ].join('\n');

    for (final userPrompt in [prompt, '$prompt\n$_strictPrompt']) {
      final raw = await _multimodalComplete(
        systemPrompt: _systemPrompt,
        userPrompt: userPrompt,
        imageBase64: imageBase64,
        temperature: 0.1,
        maxTokens: _maxTokens,
      ).timeout(_answerTimeout);

      final answer = raw == null ? null : _Answer.tryParse(raw);
      if (answer != null) return answer;

      debugPrint('StatementExtractor: the answer could not be read');
    }

    return null;
  }

  /// How many of the first [rows] are movements that the AI had returned before,
  /// in [previous], and whether it went back instead of repeating the last ones.
  ({int length, bool isRestart}) _findOverlap(
    List<dynamic> previous,
    List<dynamic> rows,
    DateTime pivotDate,
  ) {
    final before = [for (final raw in previous) _keyOf(raw, pivotDate)];
    final after = [for (final raw in rows) _keyOf(raw, pivotDate)];

    // The first match is the one with more rows in common
    for (var start = 0; start < before.length; start++) {
      final length = min(before.length - start, after.length);
      final isAtTheEnd = start + length == before.length;

      // One or two movements can be equal to some older ones by chance
      if (length == 0 || (!isAtTheEnd && length < 3)) continue;

      if (listEquals(
        before.sublist(start, start + length),
        after.sublist(0, length),
      )) {
        return (length: length, isRestart: start == 0 || !isAtTheEnd);
      }
    }

    return (length: 0, isRestart: false);
  }

  /// What identifies a movement, however the AI writes it. The confidence, for
  /// example, changes each time.
  Object _keyOf(dynamic raw, DateTime pivotDate) {
    final row = _mapRow(raw, pivotDate);

    return row == null
        ? jsonEncode(raw)
        : (
            row.amount,
            row.kind == 'income',
            row.date,
            row.description.trim().toLowerCase().replaceAll(
              RegExp(r'\s+'),
              ' ',
            ),
          );
  }

  /// Returns null if it is not a movement with an amount
  ExtractedRow? _mapRow(dynamic raw, DateTime pivotDate) {
    if (raw is! Map) return null;
    final map = raw.cast<String, dynamic>();

    final amountRaw = map['amount'];
    final amountNum = amountRaw is num
        ? amountRaw.toDouble()
        : parsePrintedAmount(amountRaw?.toString() ?? '');
    if (amountNum == null) return null;
    final amount = amountNum.abs();

    final rawKind = map['kind']?.toString().toLowerCase();
    final kind =
        (rawKind == 'income' || rawKind == 'expense' || rawKind == 'fee')
        ? rawKind!
        : 'expense';

    final dateHint = map['date_hint']?.toString();
    final timeHint = map['time_hint']?.toString();
    final day = _resolveDay(dateHint, pivotDate);
    final date = _addTime(day ?? DateUtils.dateOnly(pivotDate), timeHint);

    final description = map['description']?.toString() ?? '';

    final confidenceRaw = map['confidence'];
    final confidence = confidenceRaw is num
        ? confidenceRaw.toDouble().clamp(0.0, 1.0).toDouble()
        : null;

    return ExtractedRow(
      id: generateUUID(),
      amount: amount,
      kind: kind,
      date: date,
      description: description,
      confidence: confidence,
      isDateUnknown: day == null,
    );
  }

  /// Returns null if the date can not be read, or if it is later than the
  /// capture.
  DateTime? _resolveDay(String? dateHint, DateTime pivotDate) {
    final pivotDay = DateUtils.dateOnly(pivotDate);
    final hint = dateHint?.trim().toUpperCase() ?? '';

    if (hint == 'HOY') return pivotDay;
    if (hint == 'AYER') return DateUtils.addDaysToDate(pivotDay, -1);

    final date = parsePrintedDate(hint, writtenOn: pivotDay);

    return date == null || DateUtils.dateOnly(date).isAfter(pivotDay)
        ? null
        : DateUtils.dateOnly(date);
  }

  DateTime _addTime(DateTime baseDate, String? timeHint) {
    if (timeHint == null || timeHint.trim().isEmpty) return baseDate;

    final match = RegExp(
      r'^\s*(\d{1,2}):(\d{2})\s*(AM|PM)?\s*$',
      caseSensitive: false,
    ).firstMatch(timeHint);
    if (match == null) return baseDate;

    var hour = int.tryParse(match.group(1) ?? '') ?? 0;
    final minute = int.tryParse(match.group(2) ?? '') ?? 0;
    final suffix = match.group(3)?.toUpperCase();
    if (suffix == 'PM' && hour < 12) hour += 12;
    if (suffix == 'AM' && hour == 12) hour = 0;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return baseDate;

    return DateTime(baseDate.year, baseDate.month, baseDate.day, hour, minute);
  }
}

class _Answer {
  const _Answer(this.rows, {this.hasMore, this.isCut = false});

  final List<dynamic> rows;

  /// Whether there are more movements after these ones, if the AI said it
  final bool? hasMore;

  /// Whether the answer ends abruptly, because it was too long
  final bool isCut;

  static _Answer? tryParse(String raw) {
    // It can be surrounded by a markdown block or by an explanation
    final start = raw.indexOf('{');
    if (start < 0) return null;

    final end = raw.lastIndexOf('}');
    final answer = end < start
        ? null
        : _tryDecode(raw.substring(start, end + 1));

    if (answer is Map) {
      final rows = answer['transactions'];
      final more = answer['more'];

      return rows is List
          ? _Answer(rows, hasMore: more is bool ? more : null)
          : null;
    }

    final list = raw.indexOf('[', max(raw.indexOf('"transactions"'), 0));
    if (list < 0 || !raw.contains('"transactions"')) return null;

    // The rows are flat objects, so each one ends in the first brace
    final rows = [
      for (final match in RegExp(r'\{[^{}]*\}').allMatches(raw, list))
        ?_tryDecode(match.group(0)!),
    ];

    return rows.isEmpty ? null : _Answer(rows, isCut: true);
  }

  static Object? _tryDecode(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }
}
