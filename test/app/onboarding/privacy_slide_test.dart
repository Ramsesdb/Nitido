import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/onboarding/slides/s06_privacy.dart';
import 'package:nitido/app/onboarding/slides/s11_ready.dart';
import 'package:nitido/app/settings/pages/ai/wizard/steps/s1_welcome.step.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// All the texts of [page], which is shown in a tall phone so nothing is left out.
Future<String> _textsOf(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    TranslationProvider(
      child: MaterialApp(home: Scaffold(body: page)),
    ),
  );

  return tester
      .widgetList<Text>(find.byType(Text))
      .map((text) => text.data)
      .join(' ');
}

void main() {
  testWidgets('the privacy slide says what can leave the phone', (
    tester,
  ) async {
    final texts = await _textsOf(tester, Slide06Privacy(onNext: () {}));

    expect(texts, contains('a tu cuenta en la nube'));
    expect(texts, contains('proveedor de IA'));
    expect(texts, contains('informe a Google'));
    expect(texts, isNot(contains('No salen de tu teléfono')));
  });

  testWidgets('the ready slide does not say the data only stays on the phone', (
    tester,
  ) async {
    final texts = await _textsOf(
      tester,
      Slide11Ready(onFinish: () {}, isFinishing: false),
    );

    expect(texts, contains('en la nube solo si tú lo activas'));
  });

  testWidgets('the AI setup does not promise to record movements by itself', (
    tester,
  ) async {
    final texts = await _textsOf(
      tester,
      S1WelcomeStep(
        currentStep: 1,
        totalSteps: 6,
        onStart: () {},
        onLater: () {},
      ),
    );

    expect(texts, contains('Vos los confirmás'));
    expect(texts, isNot(contains('crea transacciones')));
  });
}
