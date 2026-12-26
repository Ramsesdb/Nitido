import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Why the pasted text can not be read.
enum AiBlockError {
  empty,
  tooBig,
  notFound,
  cutOff,
  invalid,
  severalBlocks,
  unknownVersion,
  noRows,
  tooManyRows,
}

class AiBlockException implements Exception {
  AiBlockException(this.error);

  final AiBlockError error;

  @override
  String toString() => 'AiBlockException(${error.name})';
}

/// The movements that an AI wrote as JSON, in the format of
/// `aiInstructions`.
class AiBlock {
  AiBlock._(this.rows, this.fingerprint);

  static const maxChars = 100 * 1000;
  static const maxRows = 100;

  /// Beyond this, it is not an answer of an AI.
  static const _maxKeys = 20;

  static const _key = '"movimientos"';
  static const _fields = [
    'tipo',
    'importe',
    'moneda',
    'fecha',
    'concepto',
    'cuenta',
    'categoria',
    'cuenta_destino',
    'importe_destino',
    'nota',
  ];

  final List<Object?> rows;

  /// The same for the same movements, however they are written: it tells a block
  /// pasted twice from another one.
  final String fingerprint;

  /// Reads the only block of [text], that can have other text around.
  static AiBlock parse(String text) {
    if (text.trim().isEmpty) throw AiBlockException(AiBlockError.empty);
    if (text.length > maxChars) throw AiBlockException(AiBlockError.tooBig);

    Map<String, dynamic> block;
    try {
      block = _find(text);
    } on AiBlockException catch (e) {
      // Some apps change the quotes when copying
      final straight = text.replaceAll(RegExp('[“”]'), '"');
      if (e.error != AiBlockError.notFound || straight == text) rethrow;
      block = _find(straight);
    }
    if ('${_plain(block['v']) ?? 1}' != '1') {
      throw AiBlockException(AiBlockError.unknownVersion);
    }
    final rows = block['movimientos'];
    if (rows is! List) throw AiBlockException(AiBlockError.invalid);
    if (rows.isEmpty) throw AiBlockException(AiBlockError.noRows);
    if (rows.length > maxRows) {
      throw AiBlockException(AiBlockError.tooManyRows);
    }

    return AiBlock._(rows, _fingerprintOf(rows));
  }

  /// What is kept of a row as its original text: the fields of the format.
  static String textOf(Map<dynamic, dynamic> row) =>
      const JsonEncoder.withIndent('  ').convert({
        for (final field in _fields)
          if (row.containsKey(field)) field: _plain(row[field]),
      });

  /// A list or an object is not read, and writing it again, or as text, could
  /// take all the memory: the ones inside of others grow as the square.
  static Object? _plain(Object? value) =>
      value is Map || value is List ? '…' : value;

  /// The only object of [text] with movements.
  static Map<String, dynamic> _find(String text) {
    Map<String, dynamic>? found;
    var foundEnd = 0;
    var isCut = false;
    var isBroken = false;

    var keys = 0;
    for (
      var key = text.indexOf(_key);
      key != -1 && keys < _maxKeys;
      key = text.indexOf(_key, key + 1)
    ) {
      // Inside of the block that was already read
      if (key < foundEnd) continue;
      keys++;

      // The object with the key starts at one of the braces before it
      var isUnclosed = false;
      var isUnreadable = false;
      var isRead = false;
      var start = text.lastIndexOf('{', key);
      for (var tries = 0; !isRead && start != -1 && tries < 20; tries++) {
        final (json, end) = _objectAt(text, start);
        if (end == null) {
          // A brace of the text around is not a block that was cut
          isUnclosed |= text.substring(start + 1).trimLeft().startsWith('"');
        } else if (end > key) {
          final object = _decode(json);
          if (object is Map<String, dynamic> &&
              object.containsKey('movimientos')) {
            if (found != null) {
              throw AiBlockException(AiBlockError.severalBlocks);
            }
            found = object;
            foundEnd = end;
            isRead = true;
          }
          isUnreadable |= object == null;
        }
        start = start == 0 ? -1 : text.lastIndexOf('{', start - 1);
      }

      // A brace inside of a text of the block that was read means nothing
      if (!isRead) {
        isCut |= isUnclosed;
        isBroken |= isUnreadable;
      }
    }

    // What is missing would be lost without a word
    if (isCut) throw AiBlockException(AiBlockError.cutOff);
    if (isBroken) throw AiBlockException(AiBlockError.invalid);
    return found ?? (throw AiBlockException(AiBlockError.notFound));
  }

  /// The object that starts at [start] and the index after it, which is null if
  /// it is never closed. It removes what some apps add when copying: line breaks
  /// inside of the texts, and odd spaces outside of them.
  static (String, int?) _objectAt(String text, int start) {
    final json = StringBuffer();
    var depth = 0;
    var isText = false;

    for (var i = start; i < text.length; i++) {
      var char = text[i];
      if (isText) {
        if (char == r'\' && i + 1 < text.length) {
          json.write(char);
          char = text[++i];
        } else if (char == '"') {
          isText = false;
        } else if (char.codeUnitAt(0) < 32) {
          char = ' ';
        }
      } else {
        switch (char) {
          case '"':
            isText = true;
          case '{':
            depth++;
          case '}':
            depth--;
          case '\u00a0' || '\u200b' || '\ufeff':
            char = ' ';
        }
      }
      json.write(char);
      if (depth == 0) return (json.toString(), i + 1);
    }

    return (json.toString(), null);
  }

  static Object? _decode(String json) {
    try {
      return jsonDecode(json);
    } on FormatException {
      return null;
    }
  }

  static String _fingerprintOf(List<Object?> rows) {
    String? normalized(Object? value) {
      if (value is num) return '${value.toDouble()}';
      final text = _plain(value)?.toString().trim() ?? '';
      return text.isEmpty ? null : text;
    }

    final data = [
      for (final row in rows)
        row is Map
            ? [
                for (final field in _fields)
                  // The capitals of these do not matter
                  field == 'tipo' || field == 'moneda'
                      ? normalized(row[field])?.toLowerCase()
                      : normalized(row[field]),
              ]
            : '${_plain(row)}',
    ];

    return '${sha256.convert(utf8.encode(jsonEncode(data)))}'.substring(0, 16);
  }
}
