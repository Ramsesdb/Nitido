import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Phones allowed in the examples: 0412-1234567, 0424-0000001...
final _fakePhone = RegExp(r'^04\d{2}-?(1234567|00000\d{2})$');
final _phone = RegExp(r'(?<![\d.])04(?:12|14|16|24|26|22)-?\d{7}(?!\d)');

/// Full name inside a payment notice ("... de X por Bs").
final _payer = RegExp(
  r'\bde ([A-ZÁÉÍÓÚÑ]{2,}(?: [A-ZÁÉÍÓÚÑ]{2,}){1,4}) por (?:Bs|\\?\$)',
);

/// Invented names contain PRUEBA: "JUAN PEREZ PRUEBA".
bool _fakeName(String name) => name.contains('PRUEBA');

/// Payment and linking codes: only repeated digits or 1234...
final _otp = RegExp(
  r'(?:clave de pago [^\n]*? es|vinculacion [^\n]*? es) (\d{6,8})',
);
final _fakeOtp = RegExp(r'^(\d)\1+$|^1234');

/// Balances written next to an account name.
final _namedBalance = RegExp(
  r"""['"][^'"\n]*(?:Banco|Banesco|Binance|Zinli)[^'"\n]*['"]\s*:\s*\d+\.\d{2}\b""",
);

const _roots = [
  'lib/core/services/auto_import',
  'lib/app/transactions/auto_import',
  'test/auto_import',
];

const _extensions = {'.dart', '.md', '.sql', '.drift', '.json', '.kt', '.yaml'};

void main() {
  test(
    'the auto-import code and its tests have no real phones, names, codes or balances',
    () {
      final found = <String>[];
      for (final root in _roots) {
        final dir = Directory(root);
        if (!dir.existsSync()) continue;
        for (final file in dir.listSync(recursive: true).whereType<File>()) {
          if (!_extensions.any(file.path.endsWith)) continue;
          final lines = file.readAsLinesSync();
          for (var i = 0; i < lines.length; i++) {
            void report(String kind) =>
                found.add('${file.path}:${i + 1} ($kind)');
            final line = lines[i];
            if (_phone
                .allMatches(line)
                .any((m) => !_fakePhone.hasMatch(m[0]!))) {
              report('phone');
            }
            if (_payer.allMatches(line).any((m) => !_fakeName(m[1]!))) {
              report('name');
            }
            if (_otp.allMatches(line).any((m) => !_fakeOtp.hasMatch(m[1]!))) {
              report('code');
            }
            if (_namedBalance.hasMatch(line)) report('balance');
          }
        }
      }
      // Only the paths: the values must not end up in the public CI log.
      expect(found, isEmpty, reason: found.join('\n'));
    },
  );
}
