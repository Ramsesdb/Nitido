import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/settings/pages/ai/ai_settings.page.dart';
import 'package:nitido/core/services/ai/ai_credentials_store.dart';
import 'package:nitido/core/services/ai/ai_provider_type.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../support/app_database.dart';
import '../support/app_pages.dart';

void main() {
  useAppDatabase();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('a server address without https is not saved', (tester) async {
    await openPage(tester, const AiSettingsPage());

    Future<void> save(String address) async {
      await tester.enterText(
        find.widgetWithText(TextField, 'Base URL (opcional)'),
        address,
      );
      await tester.ensureVisible(find.text('Guardar'));
      await tester.tap(find.text('Guardar'));
      await settle(tester);
    }

    Future<String?> saved() => real(tester, () async {
      final credentials = await AiCredentialsStore.instance.loadCredentials(
        AiProviderType.nexus,
      );
      return credentials?.baseUrl;
    });

    await tester.enterText(
      find.widgetWithText(TextField, 'API Key'),
      'sk-test',
    );
    await save('http://ai.example.com');
    expect(find.text(t.nitido_ai.ai_error_insecure_address), findsOneWidget);
    expect(await saved(), isNull);

    await save('ai.example.com');
    expect(await saved(), 'https://ai.example.com');
    await closeApp(tester);
  });
}
