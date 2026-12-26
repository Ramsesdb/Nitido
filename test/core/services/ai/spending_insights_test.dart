import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/date-utils/date_period_state.dart';
import 'package:nitido/core/services/ai/spending_insights_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/app_database.dart';
import '../../../support/hidden_mode.dart';

void main() {
  useAppDatabase();
  setUpAll(enableHiddenMode);

  final now = DateTime.now();
  final thisMonth = DateTime(now.year, now.month);
  final previousMonth = DateTime(now.year, now.month - 1);
  final sent = <String>[];

  setUp(() async {
    sent.clear();
    HiddenModeService.instance.unlockWithBiometric();
    SharedPreferences.setMockInitialValues({});
    appStateSettings[SettingKey.nexusAiEnabled] = '1';
    appStateSettings[SettingKey.aiInsightsEnabled] = '1';
    appStateSettings[SettingKey.activeAiProvider] = 'openai';
    FlutterSecureStorage.setMockInitialValues({
      'ai_credentials_openai': jsonEncode({'apiKey': 'k'}),
    });
    await addAccount('usd');
  });

  Future<String?> insight({
    String? reply = 'You spent more',
    bool forceRefresh = false,
  }) async {
    final result = await http.runWithClient(
      () => SpendingInsightsService.instance.generateInsights(
        periodState: const DatePeriodState(),
        forceRefresh: forceRefresh,
      ),
      () => MockClient((request) async {
        final messages = (jsonDecode(request.body) as Map)['messages'] as List;
        sent.add((messages.last as Map)['content'] as String);

        return reply == null
            ? http.Response('', 500)
            : http.Response(
                jsonEncode({
                  'choices': [
                    {
                      'message': {'content': reply},
                    },
                  ],
                }),
                200,
              );
      }),
    );
    return result?.text;
  }

  test('compares what was spent, as positive', () async {
    await addTransaction('before', -100, account: 'usd', date: previousMonth);
    await addTransaction('now', -300, account: 'usd', date: thisMonth);

    expect(await insight(), 'You spent more');
    expect(sent.single, contains('- category: 300.00 vs 100.00 (200.0%)'));
  });

  test('only compares the same days of the previous month', () async {
    // The same time after the start as now, and a bit more
    final later = previousMonth
        .add(now.difference(thisMonth))
        .add(const Duration(minutes: 5));
    // At the end of a month that is longer than the previous one
    if (!later.isBefore(thisMonth)) return;

    await addTransaction('now', -300, account: 'usd', date: thisMonth);
    await addTransaction('later', -100, account: 'usd', date: later);

    await insight();

    expect(sent.single, contains('Nuevo gasto: 300.00 en category'));
  });

  test('asks once a day, unless it failed or the user wants other', () async {
    await addTransaction('now', -300, account: 'usd', date: thisMonth);

    expect(await insight(reply: null), 'IA no disponible');
    expect(await insight(reply: 'first'), 'first');
    expect(await insight(reply: 'second'), 'first');
    expect(sent, hasLength(2));
    expect(await insight(reply: 'third', forceRefresh: true), 'third');
  });

  test('without expenses it does not ask', () async {
    await insight();

    expect(sent, isEmpty);
  });

  test('with Hidden Mode locked, nothing hidden is sent nor shown', () async {
    await addAccount('secret', type: AccountType.saving);
    await addTransaction('now', -300, account: 'usd', date: thisMonth);
    await addTransaction('hidden', -7777, account: 'secret', date: thisMonth);

    expect(await insight(reply: 'about 8077'), 'about 8077');
    HiddenModeService.instance.lock();
    expect(await insight(reply: 'about 300'), 'about 300');
    expect(sent.last, contains('300.00'));
    expect(sent.last, isNot(contains('8077')));
  });
}
