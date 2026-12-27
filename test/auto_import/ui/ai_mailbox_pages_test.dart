import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:nitido/app/settings/pages/ai/claude_mailbox.page.dart';
import 'package:nitido/app/settings/pages/backup/backup_settings.page.dart';
import 'package:nitido/app/transactions/auto_import/ai_paste/ai_share.page.dart';
import 'package:nitido/app/transactions/auto_import/pending_imports.page.dart';
import 'package:nitido/app/transactions/auto_import/widgets/pending_import_tile.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_config.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../support/app_database.dart';
import '../../support/file_picker.dart';
import '../../support/hidden_mode.dart';
import '../support/catch_up.dart';
import '../support/fake_mailbox.dart';
import '../support/review_app.dart';

final mailbox = AiMailbox.instance;

Map<String, Object?> expenseOfClaude(
  double amount, {
  String currency = 'USD',
}) => {
  'tipo': 'gasto',
  'importe': amount,
  'moneda': currency,
  'fecha': DateFormat(
    'yyyy-MM-dd',
  ).format(DateTime.now().subtract(const Duration(days: 1))),
  'concepto': 'Panaderia Uno',
  'cuenta': 'Efectivo',
  'categoria': 'Comida',
};

void main() {
  useReviewApp();

  late FakeMailbox server;
  String? copied;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    server = FakeMailbox();
    mailbox.httpClient = server.client;
    copied = null;
    await addAccount('Efectivo', iniValue: 100);
    await addAccount('Ahorro', type: AccountType.saving);
    await addCategory('Comida', type: CategoryType.E);
    // As when the app starts: unlocked unless the Hidden Mode is on
    await HiddenModeService.instance.init();
  });

  tearDown(mailbox.dispose);

  void watchClipboard(WidgetTester tester) {
    const channel = MethodChannel('com.nitido.app/clipboard');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      copied = call.arguments as String;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  /// The server takes the keys that the app made.
  MailboxConfig giveKeys() {
    final config = mailbox.state.value.config!;
    server
      ..appKey = config.appKey
      ..aiKey = config.aiKey;
    return config;
  }

  Future<void> connect(WidgetTester tester) => onDb(tester, () async {
    await mailbox.setUp();
    giveKeys();
    await mailbox.connect('https://mailbox.test');
  });

  bool shows(String text) => find.textContaining(text).evaluate().isNotEmpty;

  Future<void> waitFor(WidgetTester tester, String text) async {
    for (var i = 0; i < 300 && !shows(text); i++) {
      await settle(tester, 1);
    }
    await settle(tester, 4);
  }

  testWidgets('it is off until it is set up, and then it is connected with the '
      'keys that are copied as sensitive', (tester) async {
    watchClipboard(tester);
    await openPages(tester, [const ClaudeMailboxPage()]);
    await waitFor(tester, 'Start');
    final asked = server.requests.length;

    await tester.tap(find.text('Start'));
    await waitFor(tester, 'CLAVE_IA');
    final config = giveKeys();
    final isKeyShown = shows(config.aiKey);
    await tester.tap(find.byTooltip('Copy').first);
    await settle(tester);
    final copiedKey = copied;
    await tester.tap(find.text('Show'));
    await settle(tester);
    final isKeyShownAfter = shows(config.aiKey);

    await tester.enterText(find.byType(TextField), 'mailbox.test');
    await tester.tap(find.text('Test and connect'));
    await waitFor(tester, 'Connected');
    final shownAddress = shows('https://mailbox.test/mcp');
    final isShared = !shows('Claude does not see your accounts');

    await closeApp(tester);

    expect(asked, 0);
    expect((isKeyShown, isKeyShownAfter), (false, true));
    expect(copiedKey, config.aiKey);
    expect(mailbox.state.value.config!.address, 'https://mailbox.test');
    expect((shownAddress, isShared), (true, false));
  });

  testWidgets('a wrong address is told, and the keys can be deleted', (
    tester,
  ) async {
    await openPages(tester, [const ClaudeMailboxPage()]);
    await waitFor(tester, 'Start');
    await tester.tap(find.text('Start'));
    await waitFor(tester, 'CLAVE_IA');
    giveKeys();

    await tester.enterText(find.byType(TextField), 'http://mailbox.test');
    await tester.tap(find.text('Test and connect'));
    await waitFor(tester, 'It has to start with https://');
    final isTold = shows('It has to start with https://');
    final address = mailbox.state.value.config!.address;

    // It asks first: they may be in Cloudflare already
    await tester.tap(find.text('Delete the keys'));
    await settle(tester);
    final isAsked = mailbox.state.value.config != null;
    await tester.tap(find.widgetWithText(FilledButton, 'Delete the keys'));
    await waitFor(tester, 'Start');
    await closeApp(tester);

    expect((isTold, isAsked), (true, true));
    expect(address, isNull);
    expect(server.requests, isEmpty);
    expect(mailbox.state.value.config, isNull);
  });

  testWidgets('what is shared is chosen and shown before sending it', (
    tester,
  ) async {
    await onDb(tester, enableHiddenMode);
    addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));
    await connect(tester);
    await openPages(tester, [const AiSharePage.mailbox()]);
    await waitFor(tester, 'My accounts: Efectivo (USD)');
    // While the Hidden Mode is on, the saving accounts are not offered
    final isSavingsOffered = shows('Ahorro (USD)');
    final isToldWhy = shows('saving accounts are not shared');
    final preview = shows('Expense categories: ');

    await tester.tap(find.text('Share with Claude'));
    await waitFor(tester, 'Done. Claude can see this now.');
    await closeApp(tester);

    expect((isSavingsOffered, isToldWhy, preview), (false, true, true));
    expect(
      [
        for (final a in server.catalog!['cuentas'] as List)
          (a as Map)['nombre'],
      ],
      ['Efectivo'],
    );
  });

  testWidgets('going back while it is sharing closes only that screen', (
    tester,
  ) async {
    final answer = Completer<void>();
    server.beforeAnswer = (request) async {
      if (request.method == 'PUT') await answer.future;
    };
    await connect(tester);
    await openPages(tester, [
      const Scaffold(body: Text('the screen before')),
      const AiSharePage.mailbox(),
    ]);
    await waitFor(tester, 'My accounts: Efectivo (USD)');

    await tester.tap(find.text('Share with Claude'));
    await settle(tester);
    // The network is slow, and the user leaves
    await tester.pageBack();
    await settle(tester);
    answer.complete();
    await waitFor(tester, 'Done. Claude can see this now.');
    // Over the screen of the start of the app
    final isStillThere = navigatorKey.currentState!.canPop();
    await closeApp(tester);

    expect(isStillThere, isTrue);
  });

  testWidgets('what is opened while it is sharing is not closed', (
    tester,
  ) async {
    final answer = Completer<void>();
    server.beforeAnswer = (request) async {
      if (request.method == 'PUT') await answer.future;
    };
    await connect(tester);
    await openPages(tester, [const AiSharePage.mailbox()]);
    await waitFor(tester, 'My accounts: Efectivo (USD)');

    await tester.tap(find.text('Share with Claude'));
    await settle(tester);
    // As a notification that is tapped does
    unawaited(
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('on top')),
        ),
      ),
    );
    await settle(tester);
    answer.complete();
    await waitFor(tester, 'Done. Claude can see this now.');
    final isStillOpen = shows('on top');
    navigatorKey.currentState!.pop();
    await settle(tester);
    final button = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Share with Claude'),
        matching: find.bySubtype<FilledButton>(),
      ),
    );
    await closeApp(tester);

    expect(isStillOpen, isTrue);
    expect(button.onPressed, isNotNull);
  });

  testWidgets('refreshing the inbox collects, and nothing is saved until the '
      'user confirms it', (tester) async {
    await connect(tester);
    server.propose([expenseOfClaude(12)]);
    await openPages(tester, [const PendingImportsPage()]);

    await tester.tap(find.byIcon(Icons.refresh));
    await waitFor(tester, 'Proposed by Claude');
    final beforeConfirming = await transactions(tester);
    await tester.tap(find.text('Save 1'));
    await waitFor(tester, '1 movement saved');
    final saved = await transactions(tester);
    await closeApp(tester);

    expect(beforeConfirming, isEmpty);
    expect(saved.single.value, -12);
    expect(server.pending, isEmpty);
  });

  testWidgets('what can not be added is told in the inbox, until the user '
      'discards it', (tester) async {
    await connect(tester);
    server.propose([expenseOfClaude(5, currency: 'XYZ')]);
    await openPages(tester, [const PendingImportsPage()]);

    await tester.tap(find.byIcon(Icons.refresh));
    await waitFor(tester, 'cannot be added');
    final isTold = shows('Panaderia Uno · 5.00 XYZ: unknown currency');
    final isKept = server.pending.length == 1;
    await tester.tap(find.text('Discard them'));
    await settle(tester);
    final isGone = !shows('cannot be added');
    await closeApp(tester);

    expect((isTold, isKept, isGone), (true, true, true));
    expect(server.pending, isEmpty);
  });

  testWidgets('many proposals that can not be added leave the inbox usable', (
    tester,
  ) async {
    await connect(tester);
    server.propose([
      for (var i = 1; i <= 40; i++)
        expenseOfClaude(i.toDouble(), currency: 'XYZ'),
    ]);
    // A small phone
    await openPages(tester, [const PendingImportsPage()]);
    await tester.binding.setSurfaceSize(const Size(360, 640));
    await settle(tester);

    await tester.tap(find.byIcon(Icons.refresh));
    await waitFor(tester, 'cannot be added');
    final overflow = tester.takeException();
    final shown = find.textContaining('unknown currency').evaluate().length;
    await closeApp(tester);

    expect(overflow, isNull);
    expect(shown, 3);
  });

  testWidgets('the notices of the mailbox leave room for the proposals', (
    tester,
  ) async {
    await connect(tester);
    server.propose([
      expenseOfClaude(12),
      for (var i = 1; i <= 3; i++)
        expenseOfClaude(i.toDouble(), currency: 'XYZ'),
    ]);
    server.expired = 2;
    await onDb(tester, () => mailbox.collect(isAsked: true));
    // And now the server fails: the three notices at once
    server.answer = (request) =>
        request.url.path == '/app/estado' ? FakeMailbox.error(500, 'x') : null;
    await onDb(tester, () => mailbox.collect(isAsked: true));
    // A small phone with a big text
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openPages(tester, [const PendingImportsPage()]);
    await tester.binding.setSurfaceSize(const Size(360, 640));
    await settle(tester);
    final overflow = tester.takeException();
    await tester.scrollUntilVisible(
      find.byType(PendingImportTile),
      200,
      scrollable: find
          .descendant(
            of: find.byType(TabBarView),
            matching: find.byType(Scrollable),
          )
          .last,
    );
    await settle(tester);
    final reachable = find
        .byType(PendingImportTile)
        .hitTestable()
        .evaluate()
        .length;
    await closeApp(tester);

    expect(overflow, isNull);
    expect(reachable, 1);
  });

  testWidgets('after restoring a backup from the settings it collects', (
    tester,
  ) async {
    await connect(tester);
    await onDb(tester, () async {
      await db.customStatement(
        "INSERT OR REPLACE INTO appData VALUES ('dbVersion', ?)",
        ['${db.schemaVersion}'],
      );
      final folder = File(await db.databasePath).parent;
      final backup = await BackupDatabaseService().exportDatabaseFile(
        folder.path,
      );
      selectFile(backup.path);
    });
    server.propose([expenseOfClaude(12)]);
    await openPages(tester, [const BackupSettingsPage()]);

    await tester.tap(find.text(t.backup.import.restore_backup).last);
    await settle(tester);
    await tester.tap(find.text(t.general.understood));
    for (var i = 0; i < 300 && server.pending.isNotEmpty; i++) {
      await settle(tester, 1);
    }
    final saved = await onDb(tester, () => db.select(db.pendingImports).get());
    await closeApp(tester);

    expect(server.pending, isEmpty);
    expect(saved.single.amount, 12);
  });

  testWidgets('the last button is above the navigation bar', (tester) async {
    await connect(tester);
    await openPages(tester, [const ClaudeMailboxPage()]);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    await tester.binding.setSurfaceSize(const Size(360, 640));
    await waitFor(tester, 'Connected');

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -3000));
    await settle(tester);
    final bottom = tester.getBottomLeft(find.text('Disconnect')).dy;
    await closeApp(tester);

    expect(bottom, lessThan(640 - 48));
  });

  testWidgets('disconnecting with no network asks before forgetting the keys', (
    tester,
  ) async {
    await connect(tester);
    await openPages(tester, [const ClaudeMailboxPage()]);
    await waitFor(tester, 'Connected');
    server.isDown = true;

    await tester.scrollUntilVisible(
      find.text('Disconnect'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Disconnect'));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Disconnect'));
    await waitFor(tester, 'Disconnect anyway');
    final isKept = mailbox.state.value.config != null;
    await tester.tap(find.text('Disconnect anyway'));
    await waitFor(tester, 'Start');
    await closeApp(tester);

    expect(isKept, isTrue);
    expect(mailbox.state.value.config, isNull);
  });
}
