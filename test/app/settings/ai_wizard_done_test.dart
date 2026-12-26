import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nitido/app/settings/pages/ai/wizard/steps/s6_done.step.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/ai/ai_credentials.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../support/app_database.dart';
import '../../support/app_pages.dart';

void main() {
  useAppDatabase();

  // The fonts of the wizard are downloaded, and here they never arrive
  testWidgets(
    'the last step only turns on what the user chooses',
    (tester) => http.runWithClient(
      () => chooseFeatures(tester),
      () => MockClient((_) => Completer<http.Response>().future),
    ),
  );
}

Future<void> chooseFeatures(WidgetTester tester) async {
  const keys = [
    SettingKey.nexusAiEnabled,
    SettingKey.aiCategorizationEnabled,
    SettingKey.aiChatEnabled,
  ];
  for (final key in keys) {
    appStateSettings[key] = null;
  }
  var hasFinished = false;
  await openPage(
    tester,
    S6DoneStep(
      currentStep: 5,
      totalSteps: 6,
      credentials: const AiCredentials(
        providerType: AiProviderType.gemini,
        apiKey: 'k',
      ),
      effectiveModel: 'gemini-2.5-flash',
      onFinish: () => hasFinished = true,
      onConfigureAnother: () {},
    ),
  );

  Finder switchOf(String title) => find.widgetWithText(SwitchListTile, title);
  List<bool> values() => [
    for (final tile in tester.widgetList<SwitchListTile>(
      find.byType(SwitchListTile),
    ))
      tile.value,
  ];

  expect(values(), [false, false, false]);

  // Nothing works without the main one
  await tester.tap(switchOf(t.nitido_ai.wizard_feature_chat));
  await tester.pump();
  expect(values(), [false, false, false]);

  await tester.tap(switchOf(t.nitido_ai.wizard_feature_ai));
  await tester.pump();
  await tester.tap(switchOf(t.nitido_ai.wizard_feature_chat));
  await tester.pump();
  expect(values(), [true, false, true]);
  expect(appStateSettings[SettingKey.nexusAiEnabled], isNull);

  await tester.tap(find.text('Empezar a usar nitido'));
  await settle(tester);

  expect(hasFinished, isTrue);
  expect([for (final key in keys) appStateSettings[key]], ['1', '0', '1']);
  await closeApp(tester);
}
