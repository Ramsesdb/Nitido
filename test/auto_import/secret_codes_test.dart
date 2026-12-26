import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/services/auto_import/secret_codes.dart';

/// `BankNotificationListenerTest.kt` checks the same texts.
void main() {
  final texts =
      jsonDecode(
            File(
              'test/auto_import/fixtures/secret_codes.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;

  test('a text that gives a code is dropped', () {
    for (final text in texts['dropped'] as List) {
      expect(withoutCodes(text as String), isNull, reason: text);
    }
  });

  test('the code of a payment is hidden, but the payment is not lost', () {
    for (final MapEntry(:key, :value) in (texts['hidden'] as Map).entries) {
      expect(withoutCodes(key as String), value);
    }
  });

  test('a payment is not touched because it talks about passwords', () {
    for (final text in texts['kept'] as List) {
      expect(withoutCodes(text as String), text);
    }
  });

  test('the listener of Android has the same patterns', () {
    final kotlin = File(
      'android/app/src/main/kotlin/com/nitido/app/SecretCodes.kt',
    ).readAsStringSync();

    final constants = {
      for (final m in RegExp(
        r'const val (\w+) =\s*"""(.*?)"""',
      ).allMatches(kotlin))
        m[1]!: m[2]!,
    };
    String expand(String pattern) {
      var result = pattern;
      while (constants.keys.any((name) => result.contains('\$$name'))) {
        for (final MapEntry(:key, :value) in constants.entries) {
          result = result.replaceAll('\$$key', value);
        }
      }
      return result;
    }

    final patterns = {
      for (final m in RegExp(r'"""(.*?)"""').allMatches(kotlin)) expand(m[1]!),
    };
    expect(constants, isNotEmpty);
    expect(patterns, containsAll([...codePatterns, doneMovementPattern]));
  });
}
