import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/ai/agents/agent_run_result.dart';
import 'package:nitido/core/services/ai/agents/agent_runner.dart';
import 'package:nitido/core/services/ai/agents/nitido_ai_agent.dart';
import 'package:nitido/core/services/ai/agents/quick_expense_agent.dart';
import 'package:nitido/core/services/ai/ai_service.dart';

import '../../../support/ai_gateway.dart';
import '../../../support/app_database.dart';

/// The agents with the real tools, database and requests, and a fake API.
void main() {
  useAppDatabase();

  final requests = <http.Request>[];

  void configure(String active, Map<String, Map<String, String>> credentials) {
    appStateSettings[SettingKey.activeAiProvider] = active;
    FlutterSecureStorage.setMockInitialValues({
      for (final MapEntry(:key, :value) in credentials.entries)
        'ai_credentials_$key': jsonEncode(value),
    });
  }

  setUp(() async {
    HiddenModeService.instance.unlockWithBiometric();
    requests.clear();
    configure('nexus', {
      'nexus': {'apiKey': 'k'},
    });
    await addAccount('a', iniValue: 1000);
  });

  AgentRunner runner(List<String> replies) => AgentRunner(
    ai: AiService.forTesting(client: fakeGateway(replies, requests: requests)),
  );

  const expense = {'amount': 20, 'type': 'expense', 'accountId': 'a'};
  const question = [
    {'role': 'user', 'content': 'How much do I have? And add 20 of taxi'},
  ];

  test('a query next to a write is answered before asking the user, and '
      'nothing is saved', () async {
    final agent = NitidoAiAgent(
      runner: runner([
        sseToolCalls([
          (id: 'c1', name: 'create_transaction', args: expense),
          (id: 'c2', name: 'get_balance', args: {}),
        ]),
        sseText('Done'),
      ]),
    );

    final result = await agent.run(history: question);

    expect(result.status, AgentRunStatus.needsApproval);
    expect(result.pendingApprovals.single.toolCallId, 'c1');
    expect(result.pendingApprovals.single.draft.account.id, 'a');
    expect(unansweredCalls(result.messages), {'c1'});
    expect(await db.select(db.transactions).get(), isEmpty);

    final resumed = await agent.resume(
      messages: [
        ...result.messages,
        {'role': 'tool', 'tool_call_id': 'c1', 'content': '{"ok":true}'},
      ],
    );
    expect(resumed.status, AgentRunStatus.finalText, reason: resumed.error);
    expect(resumed.finalText, 'Done');
  });

  test('a write that is not possible goes back to the model', () async {
    final result = await NitidoAiAgent(
      runner: runner([
        sseToolCalls([
          (
            id: 'c1',
            name: 'create_transaction',
            args: {...expense, 'currency': 'EUR'},
          ),
        ]),
        sseText('I need the rate'),
      ]),
    ).run(history: question);

    expect(result.status, AgentRunStatus.finalText);
    expect(requests.last.body, contains('missing_rate'));
  });

  test('tells the reason when there is no key', () async {
    configure('gemini', {
      'nexus': {'apiKey': 'old'},
    });

    final result = await NitidoAiAgent(
      runner: runner([]),
    ).run(history: question);

    expect(result.error, 'missing_api_key');
    expect(requests, isEmpty);
  });

  test('gives up after some turns', () async {
    final result = await NitidoAiAgent(
      runner: runner(
        List.filled(
          9,
          sseToolCalls([(id: 'c', name: 'get_balance', args: {})]),
        ),
      ),
    ).run(history: question);

    expect(result.status, AgentRunStatus.loopCapReached);
    expect(requests, hasLength(3));
  });

  test('uses the active provider, and never the key of other', () async {
    configure('openai', {
      'nexus': {'apiKey': 'old'},
      'openai': {'apiKey': 'new'},
    });
    await NitidoAiAgent(runner: runner([sseText('x')])).run(history: question);

    expect(requests.single.url.host, 'api.openai.com');
    expect(requests.single.headers['Authorization'], 'Bearer new');
  });

  test('the key of an own server only goes to it', () async {
    configure('nexus', {
      'nexus': {'apiKey': 'k', 'baseUrl': 'https://ai.example.com'},
    });
    await NitidoAiAgent(runner: runner([sseText('x')])).run(history: question);

    expect(requests.single.url.host, 'ai.example.com');
  });

  for (final reason in ['stop', null]) {
    test('the voice has its proposal with finish_reason $reason', () async {
      final result = await QuickExpenseAgent(
        runner: runner([
          sseToolCalls([
            (id: 'c1', name: 'create_transaction', args: expense),
          ], finishReason: reason),
        ]),
      ).run('gasté 20 en taxi');

      expect(result.status, AgentRunStatus.proposal, reason: result.error);
      expect(result.proposals.single.amount, 20);
    });
  }
}
