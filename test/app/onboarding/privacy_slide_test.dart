import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/onboarding/slides/s06_privacy.dart';

void main() {
  testWidgets('the privacy slide says what can leave the phone', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Slide06Privacy(onNext: () {})),
      ),
    );

    final texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .join(' ');

    expect(texts, contains('a tu cuenta en la nube'));
    expect(texts, contains('proveedor de IA'));
    expect(texts, contains('informe a Google'));
    expect(texts, isNot(contains('No salen de tu teléfono')));
  });
}
