import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/services/auto_import/dedupe/dedupe_checker.dart';
import 'package:nitido/core/services/auto_import/dedupe/fingerprint_registry.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:shared_preferences/shared_preferences.dart';

const bdvPackage = 'com.bancodevenezuela.bdvdigital';
const banescoPackage = 'com.banesco.samfbancamovilunificada';

/// The real pipeline (parsers, dedupe, persistence) with its own database.
class Pipeline {
  Pipeline._(this.db, this.pending)
    : orchestrator = CaptureOrchestrator.forTesting(
        db: db,
        pendingImportService: pending,
        dedupeChecker: DedupeChecker.forTesting(
          db: db,
          pendingImportService: pending,
        ),
      );

  final AppDB db;
  final PendingImportService pending;
  final CaptureOrchestrator orchestrator;

  /// Has to be called inside a test or a setUp.
  static Future<Pipeline> create() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      'ai_credentials_nexus': jsonEncode({'apiKey': 'k'}),
    });
    appStateSettings.clear();
    await FingerprintRegistry.instance.debugClear();

    final db = AppDB.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = OFF');
    addTearDown(db.close);

    return Pipeline._(db, PendingImportService.forTesting(db));
  }

  Future<void> addAccount(
    String id,
    String name,
    String currency, {
    DateTime? closingDate,
  }) => db
      .into(db.accounts)
      .insert(
        AccountInDB(
          id: id,
          name: name,
          iniValue: 0,
          date: DateTime(2020),
          closingDate: closingDate,
          type: AccountType.normal,
          iconId: 'money',
          displayOrder: 0,
          currencyId: currency,
        ),
      );

  Future<bool> notify(
    String text, {
    String sender = bdvPackage,
    String? id,
    int? postTime,
    DateTime? at,
    bool hasRemoved = false,
  }) => orchestrator.handleEvent(
    RawCaptureEvent(
      rawText: text,
      sender: sender,
      receivedAt: at ?? DateTime.now(),
      channel: CaptureChannel.notification,
      nativeNotifId: id,
      nativeNotifPostTime: postTime,
      hasRemoved: hasRemoved,
    ),
  );

  Future<bool> sms(String text) => orchestrator.handleEvent(
    RawCaptureEvent(
      rawText: text,
      sender: '2661',
      receivedAt: DateTime.now(),
      channel: CaptureChannel.sms,
    ),
  );

  Future<bool> binance(String sender, Map<String, dynamic> item) =>
      orchestrator.handleEvent(
        RawCaptureEvent(
          rawText: jsonEncode(item),
          sender: sender,
          receivedAt: DateTime.now(),
          channel: CaptureChannel.api,
        ),
      );

  Future<List<PendingImportInDB>> rows() => db.select(db.pendingImports).get();

  /// The amounts of the proposals with this status, in order.
  Future<List<double>> amounts([String status = 'pending']) async => [
    for (final row in await rows())
      if (row.status == status) row.amount,
  ];
}

/// Runs [body] while every HTTP request is answered with [answer], as the
/// message of the model, after [delay]. Returns the bodies that were sent.
///
/// Without [answer] the server fails.
Future<List<String>> withFakeAi(
  Future<void> Function() body, {
  Map<String, dynamic>? answer,
  Duration delay = Duration.zero,
}) async {
  final sent = <String>[];
  await http.runWithClient(
    body,
    () => MockClient((request) async {
      sent.add(request.body);
      await Future<void>.delayed(delay);
      if (answer == null) return http.Response('{}', 500);

      return http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'choices': [
              {
                'message': {'content': jsonEncode(answer)},
              },
            ],
          }),
        ),
        200,
      );
    }),
  );
  return sent;
}
