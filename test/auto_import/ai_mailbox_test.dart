import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:nitido/core/database/backup/backup_database_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/database/utils/app_reset.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_client.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_config.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_catalog.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_choices.dart';
import 'package:nitido/core/services/auto_import/review/batch_review.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/app_database.dart';
import '../support/file_picker.dart';
import '../support/hidden_mode.dart';
import '../support/memory_cloud.dart';
import 'support/catch_up.dart';
import 'support/fake_listener.dart';
import 'support/fake_mailbox.dart';

final mailbox = AiMailbox.instance;

/// A movement as the AI proposes it, of the day [ago] days before today.
Map<String, Object?> proposed({
  String tipo = 'gasto',
  Object? importe = 12.5,
  String moneda = 'USD',
  String concepto = 'Almuerzo',
  String? cuenta = 'Efectivo',
  String? categoria = 'Comida',
  int ago = 1,
}) => {
  'tipo': tipo,
  'importe': importe,
  'moneda': moneda,
  'fecha': DateFormat(
    'yyyy-MM-dd',
  ).format(DateTime.now().subtract(Duration(days: ago))),
  'concepto': concepto,
  'cuenta': cuenta,
  'categoria': categoria,
  'cuenta_destino': null,
  'importe_destino': null,
  'nota': null,
};

Matcher throwsProblem(MailboxProblem problem) => throwsA(
  isA<MailboxException>().having((e) => e.problem, 'problem', problem),
);

/// A file picker that runs [whileOpen] before the user picks the file of
/// [path], as the app does while the real one is in front of it.
class _SlowPicker extends FilePicker {
  _SlowPicker(this.path, this.whileOpen);

  final String path;
  final Future<void> Function() whileOpen;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    bool? allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    await whileOpen();
    return FilePickerResult([PlatformFile(name: 'file', size: 0, path: path)]);
  }
}

void main() {
  useCatchUpDatabase();

  late FakeMailbox server;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'Nitido',
      packageName: 'nitido',
      version: '1.2.3',
      buildNumber: '1',
      buildSignature: '',
    );
    server = FakeMailbox();
    mailbox.httpClient = server.client;

    await addAccount('Efectivo', iniValue: 100);
    await addCategory('Comida', type: CategoryType.E);
  });

  tearDown(mailbox.dispose);

  /// Sets up the app and the secrets of the server, as the user does.
  Future<MailboxConfig> setUpBoth() async {
    await mailbox.setUp();
    final config = mailbox.state.value.config!;
    server
      ..appKey = config.appKey
      ..aiKey = config.aiKey;
    return config;
  }

  Future<void> connect() async {
    await setUpBoth();
    await mailbox.connect('https://mailbox.test');
  }

  group('the connection', () {
    test('is off: nothing is asked and there are no keys', () async {
      await mailbox.load();

      expect(await mailbox.collect(), isNull);
      mailbox.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await mailbox.load();

      expect(server.requests, isEmpty);
      expect(await MailboxStore.instance.load(), isNull);
      expect(mailbox.state.value.config, isNull);
    });

    test('makes two keys, and keeps them when set up again', () async {
      await mailbox.setUp();
      final config = mailbox.state.value.config!;
      await mailbox.setUp();

      expect(config.appKey, isNot(config.aiKey));
      for (final key in [config.appKey, config.aiKey]) {
        expect(key, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
      }
      expect((await MailboxStore.instance.load())!.appKey, config.appKey);
      expect((await MailboxStore.instance.load())!.aiKey, config.aiKey);
    });

    test('only goes over https, to the origin of the address', () async {
      await setUpBoth();
      for (final address in [
        'http://mailbox.test',
        'ftp://mailbox.test',
        'https://user:pass@mailbox.test',
        'https://',
        '  ',
        'two words',
      ]) {
        await expectLater(
          mailbox.connect(address),
          throwsProblem(MailboxProblem.badAddress),
          reason: address,
        );
      }
      expect(server.requests, isEmpty);

      await mailbox.connect(' mailbox.test/mcp ');

      expect(mailbox.state.value.config!.address, 'https://mailbox.test');
      expect(server.log, ['GET /app/estado', 'GET /mcp']);
      for (final request in server.requests) {
        expect(request.url.scheme, 'https');
        expect(request.followRedirects, isFalse);
        expect(request.headers['user-agent'], 'Nitido/1.2.3');
      }
    });

    test('tells what does not work, and keeps no address', () async {
      final config = await setUpBoth();

      Future<void> expectProblem(MailboxProblem problem) => expectLater(
        mailbox.connect('https://mailbox.test'),
        throwsProblem(problem),
        reason: problem.name,
      );

      server.appKey = 'a' * 40;
      await expectProblem(MailboxProblem.wrongAppKey);
      server.appKey = config.appKey;
      server.aiKey = 'b' * 40;
      await expectProblem(MailboxProblem.wrongAiKey);
      server.aiKey = null;
      await expectProblem(MailboxProblem.wrongAiKey);
      server.aiKey = config.appKey;
      await expectProblem(MailboxProblem.sameKeys);
      server.aiKey = config.aiKey;

      // Not the mailbox
      server.answer = (_) => http.Response('<html></html>', 200);
      await expectProblem(MailboxProblem.unexpected);
      server.answer = (_) => FakeMailbox.json({'v': 2});
      await expectProblem(MailboxProblem.unexpected);
      server.answer = (_) =>
          http.Response('', 302, headers: {'location': 'http://other.test'});
      await expectProblem(MailboxProblem.unexpected);
      server.answer = (_) => FakeMailbox.error(500, 'error_interno');
      await expectProblem(MailboxProblem.serverError);
      server.answer = (_) => FakeMailbox.error(429, 'limite_diario');
      await expectProblem(MailboxProblem.dailyLimit);
      server.answer = null;
      server.isDown = true;
      await expectProblem(MailboxProblem.unreachable);

      expect(mailbox.state.value.config!.address, isNull);
      expect(await mailbox.collect(), isNull);
    });
  });

  group('collecting', () {
    test('puts the proposals in the inbox, and nothing else', () async {
      await connect();
      final ids = server.propose([proposed()]);

      final collection = await mailbox.collect(isAsked: true);

      expect(collection!.problem, isNull);
      final saved = await proposalById(collection.added.single);
      expect(
        (saved.channel, saved.sender, saved.bankRef, saved.status),
        (CaptureChannel.ai.dbValue, 'claude', 'ai:${ids.single}', 'pending'),
      );
      expect(
        (saved.accountId, saved.proposedCategoryId, saved.amount),
        ('Efectivo', 'Comida', 12.5),
      );
      expect(await savedTransactions(), isEmpty);
      expect(server.collected, ids);
      expect(server.pending, isEmpty);
    });

    test('tells the server only what is saved', () async {
      await connect();
      server.propose([proposed()]);
      // What is inserted is lost, as if a backup was restored meanwhile
      await db.customStatement(
        'CREATE TRIGGER lose AFTER INSERT ON pendingImports BEGIN '
        'DELETE FROM pendingImports WHERE id = NEW.id; END',
      );
      addTearDown(() => db.customStatement('DROP TRIGGER IF EXISTS lose'));

      await mailbox.collect();

      expect(server.collected, isEmpty);
      expect(server.pending, hasLength(1));
    });

    test('does not add twice what could not be confirmed', () async {
      await connect();
      final ids = server.propose([proposed(), proposed(concepto: 'Cena')]);
      server.answer = (r) => r.method == 'POST' ? http.Response('', 503) : null;

      final first = await mailbox.collect();
      server.answer = null;
      final second = await mailbox.collect();

      expect(first!.problem, MailboxProblem.serverError);
      expect(first.added, hasLength(2));
      expect(second!.problem, isNull);
      expect(second.added, isEmpty);
      expect(await proposals(), hasLength(2));
      expect(server.collected, ids);
    });

    test('does not bring back what the user decided on', () async {
      await connect();
      server.propose([proposed(), proposed(concepto: 'Cena', importe: 3)]);
      server.answer = (r) => r.method == 'POST' ? http.Response('', 503) : null;
      final added = (await mailbox.collect())!.added;
      final plan = await BatchReview.instance.plan([added.first]);
      await BatchReview.instance.confirm(plan.ready);
      await BatchReview.instance.discard([added.last]);
      server.answer = null;

      final second = await mailbox.collect();

      expect(second!.added, isEmpty);
      expect(await proposals(), hasLength(2));
      expect(await savedTransactions(), hasLength(1));
      expect(server.pending, isEmpty);
    });

    test('takes equal movements of different calls as possible duplicates, and '
        'the ones of a call as different', () async {
      await connect();
      server.propose([proposed()]);
      await mailbox.collect();
      server.propose([proposed()]);
      final second = (await mailbox.collect())!.added;
      server.propose([
        proposed(concepto: 'Café', importe: 2),
        proposed(concepto: 'Café', importe: 2),
      ]);
      final third = (await mailbox.collect())!.added;

      expect((await proposalById(second.single)).status, 'duplicate');
      expect(
        [for (final id in third) (await proposalById(id)).status],
        ['pending', 'pending'],
      );
    });

    test('leaves in the server what can not be added, until the user discards '
        'it', () async {
      await connect();
      final ids = server.propose([proposed(moneda: 'XYZ'), proposed()]);

      await mailbox.collect();

      expect(server.pending.keys, [ids.first]);
      expect(server.collected, [ids.last]);
      final rejected = mailbox.state.value.rejected;
      expect(rejected.single.id, ids.first);
      expect(rejected.single.row.error, AiRowError.currency);

      await mailbox.discard(rejected);

      expect(server.pending, isEmpty);
      expect(mailbox.state.value.rejected, isEmpty);
    });

    test('does nothing with no network or with an answer that is not of the '
        'contract', () async {
      await connect();
      server.propose([proposed()]);

      server.isDown = true;
      final offline = await mailbox.collect();
      server.isDown = false;
      server.answer = (r) => r.url.path == '/app/propuestas'
          ? FakeMailbox.json({
              'propuestas': [
                {'id': 'not an id', 'movimiento': proposed()},
              ],
            })
          : null;
      final odd = await mailbox.collect();

      expect(offline!.problem, MailboxProblem.unreachable);
      expect(odd!.problem, MailboxProblem.unexpected);
      expect(await proposals(), isEmpty);
      expect(server.collected, isEmpty);
    });

    test('a problem stays until another collect works', () async {
      await connect();
      server
        ..expired = 2
        ..propose([proposed()])
        ..answer = (r) => r.url.path == '/app/propuestas'
            ? FakeMailbox.error(500, 'error_interno')
            : null;
      await mailbox.collect();

      await mailbox.dismissExpired();
      final kept = mailbox.state.value.problem;
      server.answer = null;
      await mailbox.collect();

      expect(kept, MailboxProblem.serverError);
      expect(mailbox.state.value.problem, isNull);
    });

    test('tells of what it brings only when nobody asked', () async {
      await connect();
      final told = <int>[];
      mailbox.onNewProposals = (count) async => told.add(count);

      server.propose([proposed()]);
      await mailbox.collect(isAsked: true);
      server.propose([proposed(concepto: 'Taxi', importe: 7)]);
      await mailbox.collect();
      await mailbox.collect();

      expect(told, [2]);
    });

    test('happens when the app comes back', () async {
      await connect();
      server.propose([proposed()]);

      mailbox.didChangeAppLifecycleState(AppLifecycleState.resumed);
      // Waits for what is running
      await mailbox.load();

      expect(await proposals(), hasLength(1));
      expect(server.pending, isEmpty);
    });

    test('counts the expired proposals once', () async {
      await connect();
      server.expired = 3;

      await mailbox.collect();
      final before = mailbox.state.value.newExpired;
      await mailbox.dismissExpired();
      await mailbox.collect();
      final after = mailbox.state.value.newExpired;
      // The server was emptied: it counts from zero again
      server.expired = 0;
      await mailbox.collect();
      server.expired = 2;
      await mailbox.collect();

      expect((before, after), (3, 0));
      expect(mailbox.state.value.newExpired, 2);
    });
  });

  group('what is shared', () {
    setUp(() async {
      await addAccount('Banco 0102-1234-56789', currency: 'VES');
      await addAccount('Secreta');
      await addAccount('Ahorro', type: AccountType.saving);
      await addCategory('Sueldo', type: CategoryType.I);
      await addCategory('Casa 04121234567', type: CategoryType.E);
      await addCategory('Luz', type: null, parent: 'Casa 04121234567');
    });

    const accounts = {'Efectivo', 'Banco 0102-1234-56789', 'Secreta', 'Ahorro'};
    const categories = {'Comida', 'Casa 04121234567', 'Luz'};

    Future<void> share() => mailbox.share(
      accounts: accounts,
      shown: accounts,
      categories: categories,
    );

    test('is only the names that were chosen, without their numbers', () async {
      await const AiChoices(
        excludedAccounts: {'Secreta'},
        nicknames: {'Efectivo': 'Cartera'},
      ).save();
      await connect();
      // Nothing is sent before the user chooses
      await mailbox.collect();
      expect(server.catalog, isNull);

      await share();

      expect(server.catalog, {
        'cuentas': [
          {'nombre': 'Cartera', 'moneda': 'USD'},
          {'nombre': 'Banco', 'moneda': 'VES'},
          {'nombre': 'Ahorro', 'moneda': 'USD'},
        ],
        'categorias': [
          {'nombre': 'Comida', 'tipo': 'gasto'},
          {'nombre': 'Casa', 'tipo': 'gasto'},
          {'nombre': 'Luz', 'tipo': 'gasto', 'padre': 'Casa'},
        ],
      });
      // What is new is not shared until the user chooses it
      await addAccount('Nueva');
      await mailbox.collect();
      expect((server.catalog!['cuentas'] as List), hasLength(3));
    });

    test('matches the names that the app reads back', () async {
      await const AiChoices(nicknames: {'Efectivo': 'Cartera'}).save();
      await connect();
      await share();
      server.propose([proposed(cuenta: 'Cartera', categoria: 'Luz')]);

      final added = (await mailbox.collect())!.added;

      final saved = await proposalById(added.single);
      expect((saved.accountId, saved.proposedCategoryId), ('Efectivo', 'Luz'));
    });

    test('has no saving accounts while the Hidden Mode is on', () async {
      await connect();
      await share();
      expect((server.catalog!['cuentas'] as List), hasLength(4));

      await HiddenModeService.instance.setPin('123456');
      addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));
      HiddenModeService.instance.unlockWithBiometric();
      await mailbox.collect();

      expect(
        [
          for (final a in server.catalog!['cuentas'] as List)
            (a as Map)['nombre'],
        ],
        ['Efectivo', 'Banco', 'Secreta'],
      );
    });

    test(
      'keeps what was chosen of the accounts that could not be shown',
      () async {
        await connect();
        await share();
        await mailbox.share(
          accounts: {'Efectivo'},
          shown: {'Efectivo', 'Banco 0102-1234-56789', 'Secreta'},
          categories: {},
        );

        expect((await MailboxStore.instance.load())!.sharedAccounts, {
          'Efectivo',
          'Ahorro',
        });
      },
    );

    test('is sent again by the next collect if it could not be', () async {
      await connect();
      server.answer = (r) => r.method == 'PUT' ? http.Response('', 503) : null;

      await expectLater(share(), throwsProblem(MailboxProblem.serverError));
      server.answer = null;
      expect(server.catalog, isNull);
      await mailbox.collect();

      expect(server.catalog, isNotNull);
    });
  });

  group('disconnecting', () {
    test('empties the server and forgets the keys', () async {
      await connect();
      server.propose([proposed()]);

      await mailbox.disconnect();

      expect(server.wipes, 1);
      expect(server.pending, isEmpty);
      expect(await MailboxStore.instance.load(), isNull);
      expect(mailbox.state.value.config, isNull);
      expect(await mailbox.collect(), isNull);
    });

    test('keeps the keys when the server can not be emptied, unless the user '
        'insists', () async {
      await connect();
      server.isDown = true;

      await expectLater(
        mailbox.disconnect(),
        throwsProblem(MailboxProblem.unreachable),
      );
      expect(await MailboxStore.instance.load(), isNotNull);
      await mailbox.disconnect(isForced: true);

      expect(await MailboxStore.instance.load(), isNull);
    });
  });

  group('replacing or deleting the data', () {
    late Completer<void> asked;
    late Completer<void> answer;

    /// The server does not give the proposals until [answer].
    void holdProposals() {
      asked = Completer<void>();
      answer = Completer<void>();
      server.beforeAnswer = (request) async {
        if (request.url.path != '/app/propuestas') return;
        asked.complete();
        await answer.future;
      };
    }

    /// A backup of the data as it is now.
    Future<String> makeBackup() async {
      await db.customStatement(
        "INSERT OR REPLACE INTO appData VALUES ('dbVersion', ?)",
        ['${db.schemaVersion}'],
      );
      final folder = await Directory.systemTemp.createTemp('mailbox_');
      addTearDown(() => folder.delete(recursive: true));
      final backup = await BackupDatabaseService().exportDatabaseFile(
        folder.path,
      );
      return backup.path;
    }

    test('collects nothing while it is paused', () async {
      await connect();
      server.propose([proposed()]);

      await mailbox.pause();
      expect(await mailbox.collect(), isNull);
      mailbox.resume();
      await mailbox.collect();

      expect(await proposals(), hasLength(1));
    });

    test('tells the server nothing if it is paused while saving', () async {
      await connect();
      server.propose([proposed()]);
      // As if a restore was started just then
      final saving = db
          .tableUpdates(TableUpdateQuery.onTable(db.pendingImports))
          .listen((_) => unawaited(mailbox.pause()));
      addTearDown(saving.cancel);

      await mailbox.collect();

      expect(server.collected, isEmpty);
      expect(await proposals(), hasLength(1));
    });

    test('keeps in the server what waits while a backup is restored', () async {
      await connect();
      final backup = await makeBackup();
      final ids = server.propose([proposed()]);
      // Coming back from the picker of the file collects
      FilePicker.platform = _SlowPicker(backup, () async {
        mailbox.didChangeAppLifecycleState(AppLifecycleState.resumed);
        // Waits for it
        await mailbox.load();
      });

      expect(await BackupDatabaseService().importDatabase(), isTrue);
      final kept = [...server.pending.keys];
      await mailbox.collect();

      expect(kept, ids);
      expect(await proposals(), hasLength(1));
    });

    test(
      'does not lose what was being collected when the restore starts',
      () async {
        await connect();
        final backup = await makeBackup();
        final ids = server.propose([proposed()]);
        holdProposals();
        final collecting = mailbox.collect();
        await asked.future;

        selectFile(backup);
        final restoring = BackupDatabaseService().importDatabase();
        answer.complete();
        await restoring;
        await collecting;
        server.beforeAnswer = null;
        final kept = [...server.pending.keys];
        await mailbox.collect();

        expect(kept, ids);
        expect(await proposals(), hasLength(1));
      },
    );

    test('collects nothing while a restore is undone', () async {
      await connect();
      selectFile(await makeBackup());
      await BackupDatabaseService().importDatabase();
      final ids = server.propose([proposed()]);

      final undoing = BackupDatabaseService().undoLastRestore();
      final during = await mailbox.collect();
      await undoing;

      expect(during, isNull);
      expect(server.pending.keys, ids);
    });

    test('keeps in the server what may be replaced by the cloud', () async {
      await connect();
      final device = await Device.main(MemoryCloud());
      mailbox.sync = device.sync;
      await device.sync.syncNow();
      selectFile(await makeBackup());
      // The cloud has something newer than the backup
      await device.sync.syncNow();
      expect(
        await BackupDatabaseService(sync: device.sync).importDatabase(),
        isTrue,
      );
      final ids = server.propose([proposed()]);

      // Before the user chooses, as when the app comes back
      await mailbox.collect();
      expect(await proposals(), hasLength(1));
      expect(server.pending.keys, ids);

      // They choose the data of the cloud, that replaces the one of the backup
      await emptyDatabase(device.sync);
      await device.sync.claimOwnership();
      await device.sync.syncNow();
      await mailbox.collect();

      expect(await proposals(), hasLength(1));
      expect(server.pending, isEmpty);
    });

    test('collects nothing while the data of the cloud replaces it', () async {
      await connect();
      final ids = server.propose([proposed()]);
      final device = await Device.main(MemoryCloud());

      final emptying = emptyDatabase(device.sync);
      final during = await mailbox.collect();
      await emptying;

      expect(during, isNull);
      expect(server.pending.keys, ids);
    });

    test('collects and sends nothing while a reset is not finished', () async {
      FakeListener();
      await enableHiddenMode();
      // The reset deletes the PIN
      addTearDown(HiddenModeService.instance.disableWithDeviceAuth);
      HiddenModeService.instance.unlockWithBiometric();
      await addAccount('Ahorro', type: AccountType.saving);
      await connect();
      await mailbox.share(
        accounts: {'Efectivo', 'Ahorro'},
        shown: {'Efectivo', 'Ahorro'},
        categories: {},
      );
      server.propose([proposed()]);
      // As if the app was closed while deleting its data: the keys are there
      final preferences = await SharedPreferences.getInstance();
      await preferences.setBool('reset_unfinished', true);
      server.requests.clear();

      await mailbox.start();
      // It would send the catalog again, without the saving account
      HiddenModeService.instance.lock();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await mailbox.load();
      final asksMeanwhile = [...server.log];
      final saved = await proposals();

      expect(await finishReset(isLastTry: true), isTrue);

      expect(asksMeanwhile, isEmpty);
      expect(saved, isEmpty);
      // What is left to delete is deleted, also in the server
      expect(server.wipes, 1);
      expect(await MailboxStore.instance.load(), isNull);
    });
  });
}
