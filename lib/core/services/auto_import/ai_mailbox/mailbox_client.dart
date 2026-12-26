import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Why the mailbox could not be used.
enum MailboxProblem {
  /// The address is not a https one.
  badAddress,
  unreachable,
  serverError,
  wrongAppKey,
  wrongAiKey,
  sameKeys,
  dailyLimit,

  /// Another server, or an answer that is not the one of the contract.
  unexpected,

  /// Something failed in the app.
  failed,
}

class MailboxException implements Exception {
  const MailboxException(this.problem);

  final MailboxProblem problem;

  @override
  String toString() => 'MailboxException(${problem.name})';
}

/// The origin of the server that [text] says, or null if it is not a https
/// address. What follows the host is left out, like the `/mcp` that Claude uses.
String? mailboxAddress(String text) {
  var address = text.trim();
  if (address.isEmpty || address.contains(RegExp(r'\s'))) return null;
  if (!address.contains('://')) address = 'https://$address';

  final uri = Uri.tryParse(address);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return uri.origin;
}

class MailboxStatus {
  const MailboxStatus({
    required this.hasAiKey,
    required this.pending,
    required this.expired,
    this.lastAiUse,
  });

  factory MailboxStatus.fromJson(Map<String, dynamic> json) {
    if (json case {
      'v': 1,
      'ia_configurada': final bool hasAiKey,
      'pendientes': final int pending,
      'caducadas': final int expired,
      'ultimo_uso_ia': final String? lastAiUse,
    }) {
      return MailboxStatus(
        hasAiKey: hasAiKey,
        pending: pending,
        expired: expired,
        lastAiUse: DateTime.tryParse(lastAiUse ?? '')?.toLocal(),
      );
    }
    throw const MailboxException(MailboxProblem.unexpected);
  }

  /// Whether the server has a key for the AI.
  final bool hasAiKey;

  /// Proposals that are waiting to be collected.
  final int pending;

  /// Proposals that expired without being collected, since the server was set up
  /// or emptied.
  final int expired;

  final DateTime? lastAiUse;
}

/// A movement that the AI proposed. [movement] has the format of the rows that
/// are pasted.
typedef MailboxProposal = ({String id, Map<String, dynamic> movement});

/// The API of the app in the mailbox. Every method throws [MailboxException] if
/// the answer is not the one of the contract.
class MailboxClient {
  MailboxClient({
    required this.address,
    required this.appKey,
    required this.userAgent,
    required http.Client httpClient,
  }) : _http = httpClient;

  static const _timeout = Duration(seconds: 15);

  /// The server does not keep more than this many.
  static const _maxProposals = 500;

  final String address;
  final String appKey;
  final String userAgent;
  final http.Client _http;

  Future<MailboxStatus> status() async =>
      MailboxStatus.fromJson(await _request('GET', '/app/estado'));

  Future<void> saveCatalog(Map<String, Object> catalog) async {
    final answer = await _request('PUT', '/app/catalogo', body: catalog);
    if (answer['ok'] != true) _fail();
  }

  /// What is waiting, the oldest first.
  Future<List<MailboxProposal>> proposals() async {
    final answer = await _request(
      'GET',
      '/app/propuestas?limite=$_maxProposals',
    );
    final list = answer['propuestas'];
    if (list is! List) _fail();
    return [for (final item in list) _proposalOf(item)];
  }

  /// Tells the server that these are saved in the app, so it forgets them.
  Future<void> collect(List<String> ids) async {
    final answer = await _request(
      'POST',
      '/app/propuestas/recogidas',
      body: {'ids': ids},
    );
    if (answer['recogidas'] is! int) _fail();
  }

  /// Deletes everything that the server keeps.
  Future<void> wipe() async {
    final answer = await _request('DELETE', '/app/buzon');
    if (answer['ok'] != true) _fail();
  }

  /// Throws if the server does not take [aiKey] for the AI. No tool is called.
  Future<void> checkAiKey(String aiKey) async {
    final response = await _send('GET', '/mcp', aiKey);
    if (response.statusCode == 401) {
      throw const MailboxException(MailboxProblem.wrongAiKey);
    }
  }

  /// The references of the app are made with them.
  static final _id = RegExp(r'^[0-9A-Za-z-]+:\d+$');

  static MailboxProposal _proposalOf(Object? item) {
    if (item case {
      'id': final String id,
      'movimiento': final Map<String, dynamic> movement,
    } when id.length <= 64 && _id.hasMatch(id)) {
      return (id: id, movement: movement);
    }
    _fail();
  }

  static Never _fail() =>
      throw const MailboxException(MailboxProblem.unexpected);

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Object? body,
  }) async {
    final response = await _send(method, path, appKey, body: body);
    final answer = _jsonOf(response);
    if (response.statusCode == 200 && answer != null) return answer;

    throw MailboxException(switch ((response.statusCode, answer?['error'])) {
      (401, 'claves_iguales') => MailboxProblem.sameKeys,
      (401, 'no_autorizado') => MailboxProblem.wrongAppKey,
      (429, 'limite_diario') => MailboxProblem.dailyLimit,
      (>= 500, _) => MailboxProblem.serverError,
      _ => MailboxProblem.unexpected,
    });
  }

  static Map<String, dynamic>? _jsonOf(http.Response response) {
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      return body is Map<String, dynamic> ? body : null;
    } on FormatException {
      return null;
    }
  }

  Future<http.Response> _send(
    String method,
    String path,
    String key, {
    Object? body,
  }) async {
    final request = http.Request(method, Uri.parse('$address$path'))
      // Following it could take the key to another place
      ..followRedirects = false
      ..headers.addAll({
        'Authorization': 'Bearer $key',
        'User-Agent': userAgent,
        if (body != null) 'Content-Type': 'application/json',
      });
    if (body != null) request.body = jsonEncode(body);

    try {
      return await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);
    } catch (_) {
      throw const MailboxException(MailboxProblem.unreachable);
    }
  }
}
