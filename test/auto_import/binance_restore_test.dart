import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/pending_import/pending_import_service.dart';
import 'package:nitido/core/services/auto_import/binance/binance_sync_state.dart';
import 'package:nitido/core/services/auto_import/capture/binance_api_capture_source.dart';
import 'package:nitido/core/services/auto_import/dedupe/dedupe_checker.dart';
import 'package:nitido/core/services/auto_import/orchestrator/capture_orchestrator.dart';
import 'package:path_provider/path_provider.dart';

import '../support/app_database.dart';
import '../support/file_picker.dart';
import 'support/fake_binance.dart';
import 'support/fake_listener.dart';

/// A backup is restored while Binance has not answered yet: what it answers is
/// for the data that was replaced.
void main() {
  useAppDatabase();

  late FakeBinance binance;
  late BinanceApiCaptureSource source;
  late CaptureOrchestrator orchestrator;
  final service = BackupDatabaseService();
  final now = DateTime.now();

  setUp(() async {
    FakeListener();
    await db.delete(db.pendingImports).go();
    await (db.delete(
      db.appData,
    )..where((t) => t.appDataKey.equalsValue(AppDataKey.binanceSync))).go();

    binance = FakeBinance();
    source = await binance.createSource(db);
    orchestrator = CaptureOrchestrator.forTesting(
      db: db,
      pendingImportService: PendingImportService.instance,
      dedupeChecker: DedupeChecker.instance,
    );
    await orchestrator.registerSource(source);
  });

  tearDown(() => orchestrator.clearSources());

  Future<String> backUp() async => (await service.exportDatabaseFile(
    (await getApplicationDocumentsDirectory()).path,
  )).path;

  /// Restores [backup] during the first request whose path has [endpoint].
  void restoreWhileAsking(String endpoint, String backup) {
    var isRestored = false;
    binance.onRequest = (url) async {
      if (isRestored || !url.path.contains(endpoint)) return;
      isRestored = true;
      selectFile(backup);
      expect(await service.importDatabase(), isTrue);
    };
  }

  test('a movement that the backup does not have is read again', () async {
    await BinanceSyncState(
      db,
    ).setCursor('binance:c2c_p2p', now.subtract(const Duration(days: 20)));
    final backup = await backUp();

    // Read after the backup
    FakeBinance.addP2p(
      binance.p2p,
      'A',
      now.subtract(const Duration(days: 12)),
    );
    expect(await source.poll(), isNull);

    restoreWhileAsking('c2c', backup);
    await source.poll();
    // The next time the app is opened
    await source.poll();

    expect(
      [for (final row in await db.select(db.pendingImports).get()) row.bankRef],
      ['A'],
    );
  });

  test('a balance asked before does not change the restored account', () async {
    await addAccount('binance', iniValue: 500);
    final backup = await backUp();

    // Afterwards, Binance keeps its balance
    await db
        .update(db.accounts)
        .write(const AccountsCompanion(iniValue: Value(0)));
    binance.spotUsdt = 80;
    expect(await source.syncBalance(), isTrue);

    restoreWhileAsking('/api/v3/account', backup);
    expect(await source.syncBalance(), isFalse);

    expect((await db.select(db.accounts).getSingle()).iniValue, 500);
  });
}
