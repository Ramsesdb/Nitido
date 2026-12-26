/// Runs only against the Worker of `connector/` served locally, with its secrets:
///
///     cd connector && npm ci
///     printf 'CLAVE_IA=%s\nCLAVE_APP=%s\n' <key of AI> <key of app> > .dev.vars
///     npx wrangler dev --ip 127.0.0.1 --port 8787
///     flutter test test/auto_import/ai_mailbox_e2e_test.dart \
///       --dart-define=MAILBOX_E2E=http://127.0.0.1:8787 \
///       --dart-define=MAILBOX_E2E_AI_KEY=<key of AI> \
///       --dart-define=MAILBOX_E2E_APP_KEY=<key of app>
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/ai_mailbox.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_client.dart';
import 'package:nitido/core/services/auto_import/ai_mailbox/mailbox_config.dart';

import '../support/app_database.dart';
import 'support/catch_up.dart';

const _worker = String.fromEnvironment('MAILBOX_E2E');
const _aiKey = String.fromEnvironment('MAILBOX_E2E_AI_KEY');
const _appKey = String.fromEnvironment('MAILBOX_E2E_APP_KEY');

/// Takes what the app sends to `https://mailbox.test` to the local Worker.
class _LocalWorker extends http.BaseClient {
  final _inner = IOClient(HttpClient()..findProxy = (_) => 'DIRECT');

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final local = Uri.parse(_worker);
    final url = request.url.replace(
      scheme: local.scheme,
      host: local.host,
      port: local.port,
    );

    return _inner.send(
      http.Request(request.method, url)
        ..followRedirects = request.followRedirects
        ..headers.addAll(request.headers)
        ..bodyBytes = (request as http.Request).bodyBytes,
    );
  }
}

void main() {
  useCatchUpDatabase();

  final mailbox = AiMailbox.instance;
  late _LocalWorker worker;

  setUpAll(() {
    // The tests answer 400 to every request unless told otherwise
    HttpOverrides.global = null;
  });

  /// A tool called as Claude calls it.
  Future<Map<String, dynamic>> tool(
    String name, [
    Map<String, Object?> arguments = const {},
  ]) async {
    final response = await worker.post(
      Uri.parse('$_worker/mcp'),
      headers: {
        'Authorization': 'Bearer $_aiKey',
        'Content-Type': 'application/json',
        'Accept': 'application/json, text/event-stream',
      },
      body: jsonEncode({
        'jsonrpc': '2.0',
        'id': 1,
        'method': 'tools/call',
        'params': {'name': name, 'arguments': arguments},
      }),
    );
    // The server may answer as an event stream, as MCP allows
    final body = utf8.decode(response.bodyBytes);
    final data = const LineSplitter()
        .convert(body)
        .where((line) => line.startsWith('data:'))
        .map((line) => line.substring('data:'.length))
        .firstOrNull;
    final answer = jsonDecode(data ?? body) as Map;
    final content = (answer['result'] as Map)['content'] as List;

    return jsonDecode((content.first as Map)['text'] as String)
        as Map<String, dynamic>;
  }

  test(
    'the app and the Worker follow the same contract',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      worker = _LocalWorker();
      mailbox.httpClient = worker;
      addTearDown(mailbox.dispose);
      await addAccount('Efectivo', iniValue: 100);
      await addAccount('Banco 0102-1234-56789', currency: 'VES');
      await addCategory('Comida', type: CategoryType.E);

      // Wrong keys are told apart
      for (final (app, ai, problem) in [
        ('x' * 40, _aiKey, MailboxProblem.wrongAppKey),
        (_appKey, 'x' * 40, MailboxProblem.wrongAiKey),
      ]) {
        await MailboxStore.instance.save(MailboxConfig(appKey: app, aiKey: ai));
        await expectLater(
          mailbox.connect('https://mailbox.test'),
          throwsA(
            isA<MailboxException>().having(
              (e) => e.problem,
              'problem',
              problem,
            ),
          ),
        );
      }

      await MailboxStore.instance.save(
        const MailboxConfig(appKey: _appKey, aiKey: _aiKey),
      );
      await mailbox.connect('https://mailbox.test');
      await mailbox.share(
        accounts: {'Efectivo', 'Banco 0102-1234-56789'},
        shown: {'Efectivo', 'Banco 0102-1234-56789'},
        categories: {'Comida'},
      );

      final catalog = await tool('ver_catalogo');
      expect(catalog['cuentas'], [
        {'nombre': 'Efectivo', 'moneda': 'USD'},
        {'nombre': 'Banco', 'moneda': 'VES'},
      ]);
      expect(catalog['categorias'], [
        {'nombre': 'Comida', 'tipo': 'gasto', 'padre': null},
      ]);

      final yesterday = DateFormat(
        'yyyy-MM-dd',
      ).format(DateTime.now().subtract(const Duration(days: 1)));
      final proposed = await tool('proponer_movimientos', {
        'movimientos': [
          {
            'tipo': 'gasto',
            'importe': 12.5,
            'moneda': 'USD',
            'fecha': yesterday,
            'concepto': 'Panaderia Uno',
            'cuenta': 'Efectivo',
            'categoria': 'Comida',
          },
          {
            'tipo': 'transferencia',
            'importe': 10,
            'moneda': 'USD',
            'fecha': yesterday,
            'cuenta': 'Efectivo',
            'cuenta_destino': 'Banco',
            'importe_destino': 500,
          },
        ],
      });
      expect(proposed['recibidos'], 2);

      final collection = await mailbox.collect(isAsked: true);
      expect(collection!.problem, isNull);
      expect(collection.added, hasLength(2));
      final rows = await proposals();
      expect(
        {for (final p in rows) (p.accountId, p.receivingAccountId, p.status)},
        {
          ('Efectivo', null, 'pending'),
          ('Efectivo', 'Banco 0102-1234-56789', 'pending'),
        },
      );
      expect(await savedTransactions(), isEmpty);
      expect(mailbox.state.value.status!.lastAiUse, isNotNull);

      final after = await tool('ver_propuestas');
      expect((after['esperando_a_la_app'], after['recogidas']), (0, 2));
      expect((await mailbox.collect(isAsked: true))!.added, isEmpty);

      await mailbox.disconnect();
      expect((await tool('ver_catalogo'))['catalogo'], isNull);
    },
    skip: _worker.isEmpty ? 'Needs a local Worker: see above' : false,
  );
}
