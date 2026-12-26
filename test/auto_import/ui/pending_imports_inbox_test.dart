import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/auto_import/pending_imports.page.dart';
import 'package:nitido/app/transactions/auto_import/widgets/pending_import_tile.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:nitido/main.dart';

import '../../support/app_database.dart';
import '../support/fake_binance.dart';
import '../support/review_app.dart';

void main() {
  useReviewApp();

  bool shows(String text) => find.textContaining(text).evaluate().isNotEmpty;

  Future<bool> waitFor(WidgetTester tester, String text) async {
    for (var i = 0; i < 100 && !shows(text); i++) {
      await settle(tester, 1);
    }
    return shows(text);
  }

  testWidgets('a possible duplicate can be reviewed, rejected and recovered', (
    tester,
  ) async {
    await addProposal(tester, amount: 10, ref: 'A');
    await addProposal(
      tester,
      amount: 0.00000123,
      currency: 'BTC',
      ref: 'B',
      status: TransactionProposalStatus.duplicate,
    );
    await openPages(tester, [const PendingImportsPage()]);
    final tiles = find.byType(PendingImportTile).evaluate().length;
    final title = shows('Posibles duplicados');
    final amount = shows('0,00000123 BTC');

    Future<String> status() => onDb(tester, () async {
      final rows = await db.select(db.pendingImports).get();
      return rows.firstWhere((r) => r.bankRef == 'B').status;
    });

    await tester.drag(
      find.byType(PendingImportTile).last,
      const Offset(1300, 0),
    );
    await settle(tester);
    final rejected = await status();
    await tester.tap(find.text('Deshacer'));
    await settle(tester);
    final recovered = await status();
    await closeApp(tester);

    expect((tiles, title, amount), (2, true, true));
    expect(rejected, TransactionProposalStatus.rejected.dbValue);
    expect(recovered, TransactionProposalStatus.duplicate.dbValue);
  });

  testWidgets('refreshing tells what happened', (tester) async {
    await openPages(tester, [const PendingImportsPage()]);
    await tester.tap(find.byIcon(Icons.refresh));
    await settle(tester, 4);
    final isOff = shows('Binance no esta activado');
    await closeApp(tester);

    appStateSettings[SettingKey.autoImportEnabled] = '1';
    appStateSettings[SettingKey.binanceApiEnabled] = '1';
    addTearDown(() {
      appStateSettings.remove(SettingKey.autoImportEnabled);
      appStateSettings.remove(SettingKey.binanceApiEnabled);
      return CaptureOrchestrator.instance.clearSources();
    });
    final binance = FakeBinance();
    await onDb(tester, () async {
      await addAccount('Binance');
      await CaptureOrchestrator.instance.registerSource(
        await binance.createSource(),
      );
    });
    FakeBinance.addP2p(
      binance.p2p,
      'A',
      DateTime.now().subtract(const Duration(days: 1)),
    );
    binance.fundingError = (status: 503, code: -1001);

    await openPages(tester, [const PendingImportsPage()]);
    await tester.tap(find.byIcon(Icons.refresh));
    final hasNew = await waitFor(tester, 'Movimientos nuevos por revisar: 1');
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.refresh));
    final hasError = await waitFor(tester, 'No se pudo consultar Binance');
    await closeApp(tester);

    expect((isOff, hasNew, hasError), (true, true, true));
  });

  testWidgets('the balance of Binance is adjusted if the user asks', (
    tester,
  ) async {
    addTearDown(CaptureOrchestrator.instance.clearSources);
    final binance = FakeBinance()..spotUsdt = 100;
    await onDb(tester, () async {
      await addAccount('Binance', iniValue: 5);
      await addTransaction('t', 80, account: 'Binance');
      await CaptureOrchestrator.instance.registerSource(
        await binance.createSource(),
      );
    });

    await openPages(tester, [const PendingImportsPage()]);
    await tester.tap(find.byType(PopupMenuButton<void>));
    await settle(tester);
    await tester.tap(find.text('Ajustar al saldo de Binance'));
    await settle(tester);
    await tester.tap(find.text('Ajustar'));
    final isTold = await waitFor(tester, 'Saldo de Binance ajustado');
    final balance = await onDb(
      tester,
      () => AccountService.instance
          .getAccountsMoney(
            accountIds: ['Binance'],
            convertToPreferredCurrency: false,
          )
          .first,
    );
    await closeApp(tester);

    expect(balance, 100);
    expect(isTold, isTrue);
  });

  testWidgets('on resume the screens see what the service captured', (
    tester,
  ) async {
    // With the lock, the app only paints the lock screen
    appStateData[AppDataKey.onboarded] = '1';
    appStateSettings[SettingKey.biometricEnabled] = '1';
    addTearDown(() {
      appStateSettings[SettingKey.biometricEnabled] = '0';
      appStateData.remove(AppDataKey.onboarded);
    });

    final counts = <int>[];
    late StreamSubscription<int> subscription;
    late AppDB serviceDb;
    await onDb(tester, () async {
      subscription = PendingImportService.instance.watchPendingCount().listen(
        counts.add,
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
      final path =
          (await db.customSelect('PRAGMA database_list').get())
                  .first
                  .data['file']
              as String;
      serviceDb = AppDB.forTesting(NativeDatabase(File(path)));
    });

    // The logo of the lock screen cannot be painted here
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (_) {};
    await tester.pumpWidget(const InitializeApp());
    await tester.runAsync(
      () => serviceDb.customStatement(
        'INSERT INTO pendingImports '
        '(id, amount, currencyId, date, type, rawText, channel, confidence, '
        'status, createdAt) '
        "VALUES ('x', 1, 'USD', '2026-01-01 00:00:00', 'E', 'x', 'sms', 1, "
        "'pending', '2026-01-01 00:00:00')",
      ),
    );
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    await tester.pumpWidget(const SizedBox());
    // The synchronization waits a bit before uploading the changes
    await tester.pump(const Duration(seconds: 3));
    FlutterError.onError = previousOnError;
    await tester.runAsync(() async {
      await subscription.cancel();
      await serviceDb.close();
    });

    expect((counts.first, counts.last), (0, 1));
  });
}
