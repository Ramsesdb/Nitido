// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/transaction/transaction_service.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';

import 'startup_support.dart';

class _FirebaseHost implements TestFirebaseCoreHostApi {
  final _options = CoreFirebaseOptions(
    apiKey: 'k',
    projectId: 'p',
    appId: 'a',
    messagingSenderId: 'm',
  );

  @override
  Future<CoreInitializeResponse> initializeApp(
    String appName,
    CoreFirebaseOptions initializeAppRequest,
  ) async => (await initializeCore()).first;

  @override
  Future<List<CoreInitializeResponse>> initializeCore() async => [
    CoreInitializeResponse(
      name: '[DEFAULT]',
      options: _options,
      pluginConstants: {
        'plugins.flutter.io/firebase_crashlytics': {
          'isCrashlyticsCollectionEnabled': true,
        },
      },
    ),
  ];

  @override
  Future<CoreFirebaseOptions> optionsFromResource() async => _options;
}

void main() {
  testWidgets('database errors are reported without the values', (
    tester,
  ) async {
    TestFirebaseCoreHostApi.setUp(_FirebaseHost());
    final reports = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/firebase_crashlytics'),
          (call) async {
            if (call.method == 'Crashlytics#recordError') {
              reports.add('${call.arguments}');
            }
            return {'isCrashlyticsCollectionEnabled': true};
          },
        );
    final flutterHook = FlutterError.onError;
    final platformHook = PlatformDispatcher.instance.onError;
    late bool started;
    late bool hooked;
    late List<Object> escaped;

    await tester.runAsync(() async {
      useTempDocuments();
      escaped = launchApp(tester);
      started = await waitFor(() => splashReleased && uiMounted);
      final appHook = PlatformDispatcher.instance.onError;
      hooked = appHook != platformHook;
      if (!hooked) return;

      // A save that breaks a foreign key, not caught by who calls it
      final db = AppDB.instance;
      final category = (await db.select(db.categories).get()).first.id;
      reports.clear();
      try {
        await TransactionService.instance.insertTransaction(
          TransactionInDB(
            id: 'x',
            date: DateTime(2026),
            accountID: 'deleted-account',
            value: -98765.43,
            title: 'Private title',
            notes: 'Private notes',
            categoryID: category,
            type: TransactionType.expense,
            isHidden: false,
            createdAt: DateTime(2026),
          ),
        );
      } catch (e, st) {
        appHook!(e, st);
      }
      await waitFor(
        () => reports.any((r) => r.contains('Sqlite')),
        timeout: const Duration(seconds: 3),
      );
    });
    FlutterError.onError = flutterHook;
    PlatformDispatcher.instance.onError = platformHook;
    await closeApp(tester);

    expect((started, hooked), (true, true), reason: '$escaped');
    expect(reports, isNotEmpty, reason: 'the error must still be reported');
    for (final secret in ['Private title', 'Private notes', '98765']) {
      expect(reports.join(), isNot(contains(secret)));
    }
  });
}
