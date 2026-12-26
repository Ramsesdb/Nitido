import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final sources = [
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        (file.path, file.readAsStringSync()),
  ];

  test('no placeholder is left in the app', () {
    expect([
      for (final (path, code) in sources)
        if (code.contains('__nitido_')) path,
    ], isEmpty);
  });

  test('the files of the repository that the app links to exist', () {
    final links = [
      for (final (_, code) in sources)
        for (final match in RegExp(
          r'\$repositoryUrl/blob/main/([\w./-]+)',
        ).allMatches(code))
          match.group(1)!,
    ];

    expect(links, isNotEmpty);
    expect([
      for (final path in links)
        if (!File(path).existsSync()) path,
    ], isEmpty);
  });
}
