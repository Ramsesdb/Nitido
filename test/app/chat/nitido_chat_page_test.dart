import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:nitido/app/chat/nitido_chat.page.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/transaction/transaction_status.enum.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../support/ai_gateway.dart';
import '../../support/app_database.dart';
import '../../support/app_pages.dart';
import '../../support/hidden_mode.dart';

void main() {
  useAppDatabase();

  final requests = <http.Request>[];

  setUp(() {
    requests.clear();
    HiddenModeService.instance.unlockWithBiometric();
    appStateSettings[SettingKey.nexusAiEnabled] = '1';
    appStateSettings[SettingKey.aiChatEnabled] = '1';
    appStateSettings[SettingKey.activeAiProvider] = 'nexus';
    FlutterSecureStorage.setMockInitialValues({
      'ai_credentials_nexus': jsonEncode({'apiKey': 'k'}),
    });
  });

  void testChat(
    String name,
    List<String> replies,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(name, (tester) {
    final client = fakeGateway(replies, requests: requests);

    return http.runWithClient(() async {
      await openPage(tester, const NitidoChatPage());
      await body(tester);
      await closeApp(tester);
    }, () => client);
  });

  Future<void> say(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await settle(tester, 40);
  }

  Future<void> approve(WidgetTester tester) async {
    await tester.tap(find.text(t.nitido_ai.chat_tool_cta_approve));
    await settle(tester, 40);
  }

  Future<List<TransactionInDB>> saved(WidgetTester tester) =>
      real(tester, () => db.select(db.transactions).get());

  testChat(
    'the last question always reaches the model',
    [for (var i = 1; i <= 8; i++) sseText('answer $i')],
    (tester) async {
      for (var i = 1; i <= 8; i++) {
        await say(tester, 'question $i');

        expect(requests, hasLength(i));
        final messages = jsonDecode(requests.last.body)['messages'] as List;
        expect(messages.last, {'role': 'user', 'content': 'question $i'});
        expect((messages[1] as Map)['role'], 'user');
        expect(messages.length, lessThanOrEqualTo(13));
      }
    },
  );

  const taxi = (
    id: 'c1',
    name: 'create_transaction',
    args: {
      'amount': 10,
      'currency': 'USD',
      'type': 'expense',
      'accountId': 'Cash Bs',
      'title': 'Taxi',
    },
  );

  Future<void> addCashInBs(WidgetTester tester) => real(tester, () async {
    await addAccount('Cash Bs', currency: 'VES', iniValue: 100000);
    await addRate(400);
  });

  testChat(
    'what the user approves is what is saved',
    [
      sseToolCalls([taxi, (id: 'c2', name: 'get_balance', args: {})]),
      sseText('Saved'),
    ],
    (tester) async {
      await addCashInBs(tester);
      await say(tester, 'add 10 dollars of taxi');

      final sheet = find.byType(BottomSheet);
      Finder inSheet(String text) =>
          find.descendant(of: sheet, matching: find.textContaining(text));
      expect(inSheet('10 USD'), findsOneWidget);
      expect(inSheet('(VES)'), findsOneWidget);
      expect(
        tester.widget<Text>(inSheet('(VES)')).data,
        contains(RegExp('4.?000')),
      );
      expect(inSheet('Cash Bs'), findsOneWidget);
      expect(inSheet('Taxi'), findsOneWidget);
      expect(inSheet('${DateTime.now().year}'), findsOneWidget);
      expect(await saved(tester), isEmpty);

      await approve(tester);

      final transaction = (await saved(tester)).single;
      expect(transaction.value, -4000);
      expect(transaction.accountID, 'Cash Bs');
      expect(find.textContaining(t.nitido_ai.chat_error_generic), findsNothing);
    },
  );

  testChat(
    'a rejected transaction is not saved',
    [
      sseToolCalls([taxi]),
      sseText('Ok'),
    ],
    (tester) async {
      await addCashInBs(tester);
      await say(tester, 'add 10 dollars of taxi');
      await tester.tap(find.text(t.nitido_ai.chat_tool_cta_cancel));
      await settle(tester);

      expect(await saved(tester), isEmpty);
      expect(requests.last.body, contains('user_rejected'));
    },
  );

  testChat(
    'if the connection fails after saving it does not ask to repeat it',
    [
      sseToolCalls([taxi]),
    ],
    (tester) async {
      await addCashInBs(tester);
      await say(tester, 'add 10 dollars of taxi');
      await approve(tester);

      expect(await saved(tester), hasLength(1));
      expect(find.textContaining(t.nitido_ai.chat_saved), findsOneWidget);
    },
  );

  const query = (id: 'q', name: 'list_transactions', args: <String, dynamic>{});
  final savedButNoAnswer = {
    'the answer is empty': [
      sseToolCalls([query]),
      sseText(''),
    ],
    'it gives up': List.filled(3, sseToolCalls([query])),
  };
  for (final MapEntry(key: end, value: replies) in savedButNoAnswer.entries) {
    testChat(
      'if $end after saving it does not ask to repeat it',
      [
        sseToolCalls([taxi]),
        ...replies,
      ],
      (tester) async {
        await addCashInBs(tester);
        await say(tester, 'add 10 dollars of taxi');
        await approve(tester);
        await settle(tester, 40);

        expect(await saved(tester), hasLength(1));
        expect(find.textContaining(t.nitido_ai.chat_saved), findsOneWidget);
        expect(
          find.textContaining(t.nitido_ai.chat_error_generic),
          findsNothing,
        );
        expect(
          find.textContaining(t.nitido_ai.chat_error_loop_cap),
          findsNothing,
        );
      },
    );
  }

  testChat(
    'remembers what was saved when a later one is rejected, but not in the '
    'next question',
    [
      sseToolCalls([taxi]),
      sseToolCalls([(id: 'c2', name: taxi.name, args: taxi.args)]),
    ],
    (tester) async {
      await addCashInBs(tester);
      await say(tester, 'add 10 dollars of taxi, twice');
      await approve(tester);
      await tester.tap(find.text(t.nitido_ai.chat_tool_cta_cancel));
      await settle(tester, 40);

      final unavailable = find.textContaining(
        t.nitido_ai.voice_flow_gateway_unavailable,
      );
      expect(await saved(tester), hasLength(1));
      expect(find.textContaining(t.nitido_ai.chat_saved), findsOneWidget);
      expect(unavailable, findsNothing);

      await say(tester, 'hello');
      expect(find.textContaining(t.nitido_ai.chat_saved), findsOneWidget);
      expect(unavailable, findsOneWidget);
    },
  );

  for (final (days, isPending) in [(0, false), (3, true)]) {
    testChat(
      'the sheet ${isPending ? 'says' : 'does not say'} that it is pending in '
      '$days days',
      [
        sseToolCalls([
          (
            id: 'c1',
            name: taxi.name,
            args: {
              ...taxi.args,
              'date': DateTime.now()
                  .add(Duration(days: days))
                  .toIso8601String()
                  .replaceFirst(RegExp('T.*'), 'T23:59:59'),
            },
          ),
        ]),
        sseText('Ok'),
      ],
      (tester) async {
        await addCashInBs(tester);
        await say(tester, 'add 10 dollars of taxi');
        expect(
          find.text(t.nitido_ai.chat_tool_pending),
          isPending ? findsOneWidget : findsNothing,
        );
        await approve(tester);

        final status = isPending
            ? TransactionStatus.pending
            : TransactionStatus.reconciled;
        expect((await saved(tester)).single.status, status);
        expect(
          requests.last.body,
          contains(
            r'\"status\":\"'
            '${status.name}',
          ),
        );
      },
    );
  }

  /// Turns the Hidden Mode on, and leaves it unlocked.
  Future<void> useUnlockedHiddenMode(WidgetTester tester) async {
    addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));
    await real(tester, () async {
      await enableHiddenMode();
      // It emptied the storage of the keys
      await const FlutterSecureStorage().write(
        key: 'ai_credentials_nexus',
        value: jsonEncode({'apiKey': 'k'}),
      );
    });
    HiddenModeService.instance.unlockWithBiometric();
    await settle(tester);
  }

  Finder shown(String text) => find.textContaining(text, findRichText: true);

  testChat(
    'the conversation starts over when the Hidden Mode locks',
    [sseText('You have 5,000 in savings'), sseText('Hi')],
    (tester) async {
      await useUnlockedHiddenMode(tester);
      await say(tester, 'how much is saved?');
      expect(shown('5,000'), findsWidgets);

      HiddenModeService.instance.lock();
      await settle(tester);

      expect(shown('5,000'), findsNothing);
      expect(shown('how much is saved?'), findsNothing);

      await say(tester, 'hello');
      final messages = jsonDecode(requests.last.body)['messages'] as List;
      expect(messages.skip(1), [
        {'role': 'user', 'content': 'hello'},
      ]);
    },
  );

  testChat(
    'what is approved after a lock is saved and said',
    [
      sseToolCalls([taxi]),
    ],
    (tester) async {
      await useUnlockedHiddenMode(tester);
      await addCashInBs(tester);
      await say(tester, 'add 10 dollars of taxi');

      HiddenModeService.instance.lock();
      await settle(tester);
      await approve(tester);

      expect(await saved(tester), hasLength(1));
      expect(find.text(t.nitido_ai.chat_saved), findsOneWidget);
      expect(shown('add 10 dollars'), findsNothing);
      // The answer of the conversation that is gone is not asked for
      expect(requests, hasLength(1));
    },
  );

  testChat('an error says its reason', [], (tester) async {
    await say(tester, 'hello');

    expect(
      find.textContaining(t.nitido_ai.voice_flow_gateway_unavailable),
      findsOneWidget,
    );
  });

  testWidgets('with the chat disabled there is nothing to write in', (
    tester,
  ) async {
    appStateSettings[SettingKey.aiChatEnabled] = '0';
    await openPage(tester, const NitidoChatPage());

    expect(find.text(t.nitido_ai.chat_disabled), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await closeApp(tester);
  });
}
