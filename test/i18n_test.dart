import 'dart:convert';
import 'dart:io';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

void main() {
  group('i18n', () {
    test('should compile', () async {
      // The following test will fail if the i18n file is either not compiled
      // or there are compile-time errors.

      final enTranslations = await AppLocale.en.build();

      expect(enTranslations.general.account, 'Account');
    });

    test('All locales should be supported by Flutter', () {
      for (final locale in AppLocale.values) {
        // This will fail if the locale is not supported by Flutter
        expect(kMaterialSupportedLanguages, contains(locale.languageCode));
      }
    });

    // A key that only survives in another language makes slang generate an
    // override of nothing, which is a warning that fails the analysis of CI
    test('no translation keeps keys that en.json no longer has', () {
      final base = _read(File('lib/i18n/json/en.json'));
      final stale = {
        for (final file in Directory('lib/i18n/json').listSync())
          if (file is File && file.path.endsWith('.json'))
            file.path: _staleKeys(_read(file), base, ''),
      }..removeWhere((_, keys) => keys.isEmpty);

      expect(stale, isEmpty);
    });
  });
}

const _pluralForms = {'zero', 'one', 'two', 'few', 'many', 'other'};

Map<String, dynamic> _read(File file) =>
    jsonDecode(file.readAsStringSync().replaceFirst('\uFEFF', ''))
        as Map<String, dynamic>;

/// `foo(context=X)` and `foo(plural)` are modifiers of the key `foo`, and
/// slang gives `foo.bar`, `foo-bar` and `foo_bar` the same name.
String _name(String key) =>
    key.split('(').first.replaceAll(RegExp('[.-]'), '_').toLowerCase();

List<String> _staleKeys(
  Map<String, dynamic> node,
  Map<String, dynamic> base,
  String path,
) {
  final baseByName = {
    for (final MapEntry(:key, :value) in base.entries) _name(key): (key, value),
  };

  // Every language has its own plural forms
  final isPlural = base.containsKey('other');

  return [
    for (final MapEntry(:key, :value) in node.entries)
      if (!baseByName.containsKey(_name(key)) &&
          !(isPlural && _pluralForms.contains(key)))
        '$path$key'
      else if (baseByName[_name(key)]
          case (final baseKey, final Map<String, dynamic> children)
          when value is Map<String, dynamic> &&
              !key.contains('(') &&
              !baseKey.contains('('))
        ..._staleKeys(value, children, '$path$key.'),
  ];
}
