import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The mailbox of `connector/README.md`, in memory. [appKey] and [aiKey] are the
/// secrets of the Worker.
class FakeMailbox {
  String? appKey;
  String? aiKey;

  /// The proposals that are waiting, by id.
  final pending = <String, Map<String, Object?>>{};

  /// The ids that the app has said that it saved.
  final collected = <String>[];

  Map<String, Object?>? catalog;
  int expired = 0;
  int wipes = 0;

  bool isDown = false;

  /// Runs before each answer, to make the network slow.
  Future<void> Function(http.Request request)? beforeAnswer;

  /// What it answers instead, for the requests that it returns something for.
  http.Response? Function(http.Request request)? answer;

  final requests = <http.Request>[];

  late final http.Client client = MockClient(_handle);

  var _calls = 0;

  /// A call of the AI that proposes [movements]. Returns their ids.
  List<String> propose(List<Map<String, Object?>> movements) {
    final call = '00000000-0000-4000-8000-${'${_calls++}'.padLeft(12, '0')}';

    return [
      for (final (row, movement) in movements.indexed)
        _add('$call:$row', movement),
    ];
  }

  String _add(String id, Map<String, Object?> movement) {
    pending[id] = movement;
    return id;
  }

  /// What was asked, as `METHOD /path`.
  List<String> get log => [
    for (final r in requests) '${r.method} ${r.url.path}',
  ];

  static http.Response json(Object body, [int status = 200]) =>
      http.Response.bytes(
        utf8.encode(jsonEncode(body)),
        status,
        headers: {'content-type': 'application/json'},
      );

  static http.Response error(int status, String code) =>
      json({'error': code, 'mensaje': code}, status);

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    await beforeAnswer?.call(request);
    if (isDown) throw http.ClientException('Connection refused');
    if (answer?.call(request) case final response?) return response;

    final path = request.url.path;
    final isApp = path.startsWith('/app/');
    if (appKey != null && appKey == aiKey) {
      return error(401, 'claves_iguales');
    }
    final key = isApp ? appKey : aiKey;
    if (key == null || request.headers['authorization'] != 'Bearer $key') {
      return error(401, 'no_autorizado');
    }
    if (!isApp) return error(405, 'metodo_no_permitido');

    return switch ('${request.method} $path') {
      'GET /app/estado' => json({
        'v': 1,
        'ia_configurada': (aiKey?.length ?? 0) >= 32,
        'pendientes': pending.length,
        'caducadas': expired,
        'catalogo': null,
        'ultimo_uso_ia': null,
        'caducidad_dias': {'propuestas': 30, 'catalogo': 30},
      }),
      'PUT /app/catalogo' => _saveCatalog(request),
      'GET /app/propuestas' => json({
        'propuestas': [
          for (final MapEntry(:key, :value) in pending.entries)
            {
              'id': key,
              'recibida': '2026-01-01T00:00:00.000Z',
              'caduca': '2026-01-31T00:00:00.000Z',
              'movimiento': value,
            },
        ],
        'hay_mas': false,
      }),
      'POST /app/propuestas/recogidas' => _collect(request),
      'DELETE /app/buzon' => _wipe(),
      _ => error(404, 'no_existe'),
    };
  }

  /// Like the server, it takes no repeated names or unknown fields.
  http.Response _saveCatalog(http.Request request) {
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final currency = RegExp(r'^[A-Z]{3,5}$');

    bool isValid(String key, Set<String> fields) {
      final entries = (body[key] as List).cast<Map<String, dynamic>>();
      final names = {for (final e in entries) e['nombre'] as String};
      return names.length == entries.length &&
          names.every((n) => n.trim().isNotEmpty && n.length <= 100) &&
          entries.every((e) => fields.containsAll(e.keys));
    }

    if (body.keys.toSet().difference({'cuentas', 'categorias'}).isNotEmpty ||
        !isValid('cuentas', {'nombre', 'moneda'}) ||
        !(body['cuentas'] as List).every(
          (e) => currency.hasMatch((e as Map)['moneda'] as String),
        ) ||
        !isValid('categorias', {'nombre', 'tipo', 'padre'})) {
      return error(400, 'peticion_invalida');
    }

    catalog = body;
    return json({'ok': true, 'caduca': '2026-01-31T00:00:00.000Z'});
  }

  http.Response _collect(http.Request request) {
    final ids = (jsonDecode(request.body) as Map)['ids'] as List;
    if (ids.isEmpty || ids.length > 500) {
      return error(400, 'peticion_invalida');
    }

    var count = 0;
    for (final id in ids.cast<String>()) {
      if (pending.remove(id) == null) continue;
      collected.add(id);
      count++;
    }
    return json({'recogidas': count, 'ignoradas': ids.length - count});
  }

  http.Response _wipe() {
    wipes++;
    pending.clear();
    catalog = null;
    expired = 0;
    return json({'ok': true});
  }
}
