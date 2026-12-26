import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

typedef FakeToolCall = ({String id, String name, Map<String, dynamic> args});

/// An answer of an OpenAI-compatible API with a stream.
String sseToolCalls(
  List<FakeToolCall> calls, {
  String? finishReason = 'tool_calls',
}) => sse({
  'delta': {
    'tool_calls': [
      for (final (index, call) in calls.indexed)
        {
          'index': index,
          'id': call.id,
          'function': {'name': call.name, 'arguments': jsonEncode(call.args)},
        },
    ],
  },
  'finish_reason': finishReason,
});

String sseText(String text) => sse({
  'delta': {'content': text},
  'finish_reason': 'stop',
});

String sse(Map<String, dynamic> choice) =>
    'data: ${jsonEncode({
      'choices': [choice],
    })}\n\ndata: [DONE]\n\n';

/// The ids of the tool calls that no `role: 'tool'` message answers.
Set<String> unansweredCalls(List<dynamic> messages) {
  final asked = <String>{};
  final answered = <String>{};

  for (final message in messages.cast<Map<dynamic, dynamic>>()) {
    for (final call in message['tool_calls'] as List? ?? const []) {
      asked.add((call as Map)['id'] as String);
    }
    if (message['role'] == 'tool') {
      answered.add(message['tool_call_id'] as String);
    }
  }

  return asked.difference(answered);
}

/// An OpenAI-compatible API that gives [replies] in order, and an error when
/// there are no more. As the real ones, it rejects a conversation with
/// unanswered tool calls. [requests] receives what was sent to it.
http.Client fakeGateway(List<String> replies, {List<http.Request>? requests}) {
  final pending = replies.iterator;

  return MockClient((request) async {
    requests?.add(request);

    final body = jsonDecode(request.body) as Map;
    if (unansweredCalls(body['messages'] as List).isNotEmpty) {
      return http.Response('{"error": "unanswered tool calls"}', 400);
    }

    return pending.moveNext()
        ? http.Response.bytes(utf8.encode(pending.current), 200)
        : http.Response('', 503);
  });
}
