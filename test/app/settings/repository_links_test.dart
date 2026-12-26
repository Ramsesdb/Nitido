import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/settings/widgets/language_selector.dart';
import 'package:nitido/core/constants/repository.dart';

import '../../support/app_database.dart';
import '../../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  final sources = [
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        (file.path, file.readAsStringSync()),
  ];

  test('no placeholder is left in the app', () {
    final texts = [
      ...sources,
      for (final file in Directory('lib/i18n/json').listSync())
        if (file is File) (file.path, file.readAsStringSync()),
    ];

    expect([
      for (final (path, code) in texts)
        if (code.toLowerCase().contains('__nitido_')) path,
    ], isEmpty);
  });

  testWidgets('the guide of the translations opens in the repository', (
    tester,
  ) async {
    final opened = <Object?>[];
    const launcher = MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(launcher, (
      call,
    ) async {
      opened.add((call.arguments as Map)['url']);
      return true;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        launcher,
        null,
      ),
    );

    await tester.pumpWidget(
      wrapWithApp(const LanguageSelector(selectedLangTag: 'en')),
    );
    await settle(tester);

    TapGestureRecognizer? link;
    for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
      text.text.visitChildren((span) {
        if (span is TextSpan && span.recognizer is TapGestureRecognizer) {
          link = span.recognizer! as TapGestureRecognizer;
        }
        return true;
      });
    }
    link!.onTap!();
    await settle(tester);
    await unmount(tester);

    expect(opened, ['$repositoryUrl/tree/main/lib/i18n']);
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
