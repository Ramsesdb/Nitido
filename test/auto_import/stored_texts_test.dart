import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/services/auto_import/capture/capture_event_log.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/pipeline.dart';

/// The texts of the banks can have codes, names and phones.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the ones that the old versions kept are deleted', () async {
    SharedPreferences.setMockInitialValues({
      'capture_event_log': jsonEncode([
        for (final (id, age) in [('old', 72), ('new', 1)])
          {
            'id': id,
            'timestamp': DateTime.now()
                .subtract(Duration(hours: age))
                .toIso8601String(),
            'source': 'notification',
            'packageName': bdvPackage,
            'title': 'BDV',
            'content': 'La clave de pago es 11111111',
            'status': 'received',
          },
      ]),
    });
    await CaptureEventLog.instance.hydrate();

    expect(CaptureEventLog.instance.events.map((e) => e.id), ['new']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('capture_event_log'), isNot(contains('11111111')));
  });

  test('the diagnostics and the logs do not have a code', () async {
    final logs = <String>[];
    final original = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add('$message');
    addTearDown(() => debugPrint = original);

    final p = await Pipeline.create();
    const code = 'BDV: La clave de pago para procesar tu operacion es 11111111';
    await p.sms(code);
    await p.notify(code);
    await p.notify(code, sender: 'com.other');
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(CaptureEventLog.instance.events, isNotEmpty);
    expect(CaptureEventLog.instance.exportJson(), isNot(contains('11111111')));
    final prefs = await SharedPreferences.getInstance();
    for (final key in prefs.getKeys()) {
      expect('${prefs.get(key)}', isNot(contains('11111111')), reason: key);
    }
    expect(logs.join(), isNot(contains('11111111')));
  });

  test('a month after the review, the proposal loses its text', () async {
    final p = await Pipeline.create();
    final now = DateTime.now();
    for (final (id, status, days) in [
      ('to review', 'pending', 40),
      ('recent', 'confirmed', 10),
      ('old', 'confirmed', 40),
    ]) {
      await p.db
          .into(p.db.pendingImports)
          .insert(
            PendingImportsCompanion.insert(
              id: id,
              amount: 1,
              currencyId: 'USD',
              date: now,
              type: 'E',
              rawText: 'text',
              channel: 'sms',
              status: Value(status),
              createdAt: Value(now.subtract(Duration(days: days))),
            ),
          );
    }
    await p.pending.forgetOldTexts();

    expect(
      {for (final row in await p.rows()) row.id: row.rawText},
      {'to review': 'text', 'recent': 'text', 'old': ''},
    );
  });
}
