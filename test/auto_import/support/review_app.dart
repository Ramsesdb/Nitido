import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports, depend_on_referenced_packages
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;
import 'package:http/http.dart' as http;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/utils/unique_app_widgets_keys.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../support/app_database.dart';

class _HangingClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      Completer<http.StreamedResponse>().future;
}

/// For the tests that open the auto-import pages with the database of the app.
void useReviewApp() {
  fonts.httpClient = _HangingClient();
  useAppDatabase();

  setUp(() async {
    await LocaleSettings.setLocale(AppLocale.en);
    appStateSettings.addAll({
      SettingKey.font: '0',
      SettingKey.accentColor: 'auto',
      SettingKey.amoledMode: '0',
      SettingKey.themeMode: 'system',
    });
    await db.delete(db.pendingImports).go();
    await db.delete(db.appData).go();
  });
}

/// Waits for the real database and paints the result.
Future<void> settle(WidgetTester tester, [int rounds = 12]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openPages(WidgetTester tester, List<Widget> pages) async {
  await tester.binding.setSurfaceSize(const Size(1400, 1800));
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    TranslationProvider(
      child: Builder(
        builder: (context) => MaterialApp(
          navigatorKey: navigatorKey,
          scaffoldMessengerKey: snackbarKey,
          theme: getThemeData(
            context,
            isDark: false,
            amoledMode: false,
            lightDynamic: null,
            darkDynamic: null,
            accentColor: 'auto',
          ),
          locale: TranslationProvider.of(context).flutterLocale,
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const Scaffold(body: SizedBox()),
        ),
      ),
    ),
  );
  for (final page in pages) {
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
    await settle(tester);
  }
}

/// Lets the messages and the timers finish. The expectations go after it, since
/// a failure before it leaves timers that hide the error.
Future<void> closeApp(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 10));
  await settle(tester, 5);
  await tester.pumpWidget(const SizedBox());
  await settle(tester, 5);
}

Future<T> onDb<T>(WidgetTester tester, Future<T> Function() action) async =>
    (await tester.runAsync(action)) as T;

Future<List<TransactionInDB>> transactions(WidgetTester tester) =>
    onDb(tester, () => db.select(db.transactions).get());

Future<PendingImportInDB> addProposal(
  WidgetTester tester, {
  double amount = 25,
  String currency = 'USD',
  TransactionType type = TransactionType.expense,
  String sender = 'binance:pay',
  CaptureChannel channel = CaptureChannel.api,
  String? account,
  String raw = '{}',
  String? category = 'category',
  String? ref = 'REF1',
  TransactionProposalStatus status = TransactionProposalStatus.pending,
}) => onDb(tester, () async {
  final proposal = TransactionProposal.newProposal(
    accountId: account,
    amount: amount,
    currencyId: currency,
    date: DateTime.now().subtract(const Duration(hours: 1)),
    type: type,
    bankRef: ref,
    rawText: raw,
    channel: channel,
    sender: sender,
    confidence: 0.9,
    proposedCategoryId: category,
  );
  await PendingImportService.instance.insertPendingImport(
    proposal.toCompanion(status: status),
  );
  return (db.select(
    db.pendingImports,
  )..where((p) => p.id.equals(proposal.id))).getSingle();
});
