import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/account/balance_correction_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_block.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_catalog.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_choices.dart';
import 'package:nitido/core/services/auto_import/ai_paste/ai_paste_import.dart';
import 'package:nitido/core/services/auto_import/review/batch_review.dart';
import 'package:nitido/core/services/auto_import/review/imported_transaction.dart';

import '../support/app_database.dart';
import '../support/hidden_mode.dart';
import 'support/catch_up.dart';

final batch = BatchReview.instance;

/// The day [ago] days before today, as the AI writes it.
String day(int ago) => DateFormat(
  'yyyy-MM-dd',
).format(DateTime.now().subtract(Duration(days: ago)));

Map<String, Object?> row({
  String? tipo = 'gasto',
  Object? importe = 12.5,
  String? moneda = 'USD',
  String? fecha,
  String? concepto = 'Almuerzo',
  String? cuenta = 'Efectivo',
  String? categoria = 'Comida',
  String? destino,
  Object? importeDestino,
  String? nota,
}) => {
  'tipo': tipo,
  'importe': importe,
  'moneda': moneda,
  'fecha': fecha ?? day(1),
  'concepto': concepto,
  'cuenta': cuenta,
  'categoria': categoria,
  'cuenta_destino': destino,
  'importe_destino': importeDestino,
  'nota': nota,
};

String block(List<Object?> rows, {Object? version = 1}) =>
    jsonEncode({'v': version, 'movimientos': rows});

Future<AiPasteResult> paste(List<Object?> rows) =>
    AiPasteImport.instance.import(block(rows));

/// The only proposal that pasting [movement] adds.
Future<PendingImportInDB> pasteOne(Map<String, Object?> movement) async {
  final result = await paste([movement]);
  expect(result.added, hasLength(1), reason: '${result.rejected}');
  return proposalById(result.added.single);
}

Future<List<String>> statuses(AiPasteResult result) async => [
  for (final id in result.added) (await proposalById(id)).status,
];

AiBlockError? errorOf(String text) {
  try {
    AiBlock.parse(text);
    return null;
  } on AiBlockException catch (e) {
    return e.error;
  }
}

void main() {
  useCatchUpDatabase();

  setUp(() async {
    await addAccount('Efectivo', iniValue: 100);
    await addAccount('Banco de Venezuela', currency: 'VES', iniValue: 90000);
    await addCategory('Comida', type: CategoryType.E);
    await addCategory('Sueldo', type: CategoryType.I);
    await addRate(50, date: DateTime(2020));
  });

  group('the block', () {
    test('is read with text around it and however its lines arrive', () {
      final rows = [row(), row(concepto: 'Cena', importe: 3)];
      final json = block(rows);

      final texts = [
        'Claro, aquí tienes:\n\n```json\n$json\n```\n\nAvísame si falta algo.',
        'Listo. $json Eso es todo.',
        const JsonEncoder.withIndent('  ').convert(jsonDecode(json)),
        // Odd spaces and quotes of some apps
        json.replaceAll(',"', ',\u00a0\u200b"'),
        json.replaceAll('"', '”'),
        'Guardé los "movimientos" que me dijiste {así}: $json',
      ];

      for (final text in texts) {
        final parsed = AiBlock.parse(text);
        expect(parsed.rows, hasLength(2), reason: text);
        expect(parsed.fingerprint, AiBlock.parse(json).fingerprint);
      }
      // Also with other quotes after some prose with straight ones
      expect(
        AiBlock.parse(
          'Todos los "movimientos": ${json.replaceAll('"', '“')}',
        ).rows,
        hasLength(2),
      );
      // A line cut in the middle of a text
      final broken = AiBlock.parse(json.replaceAll('Almuerzo', 'Almu\nerzo'));
      expect((broken.rows.first as Map)['concepto'], 'Almu erzo');
    });

    test('is the same however the AI writes the same movements', () {
      final fingerprint = AiBlock.parse(
        block([row(importe: 12.5)]),
      ).fingerprint;

      expect(
        AiBlock.parse(
          block([
            {
              'nota': '',
              ...row(tipo: 'Gasto', moneda: 'usd', importe: 12.50),
              'extra': 1,
            },
          ]),
        ).fingerprint,
        fingerprint,
      );
      expect(
        AiBlock.parse(block([row(importe: 12.51)])).fingerprint,
        isNot(fingerprint),
      );
    });

    test('is rejected if a part of it is missing', () {
      final json = block([row(), row()]);

      for (final length in [json.length - 1, json.length - 30, 80]) {
        expect(
          errorOf(json.substring(0, length)),
          AiBlockError.cutOff,
          reason: json.substring(0, length),
        );
      }
      // Also when a whole one follows the one that was cut
      expect(
        errorOf('${json.substring(0, 80)}\nPerdón, va entero: $json'),
        AiBlockError.cutOff,
      );
    });

    test('a brace inside of a text of the block is not a cut', () {
      final json = '{"nota":"{","movimientos":${jsonEncode([row()])}}';

      expect(AiBlock.parse(json).rows, hasLength(1));
    });

    test('tells what is wrong with it', () {
      final json = block([row()]);

      expect(errorOf('  '), AiBlockError.empty);
      expect(errorOf('No tengo nada que anotar.'), AiBlockError.notFound);
      expect(errorOf('{"otra": 1}'), AiBlockError.notFound);
      expect(errorOf(block([])), AiBlockError.noRows);
      expect(errorOf(block([row()], version: 2)), AiBlockError.unknownVersion);
      expect(
        errorOf(block([for (var i = 0; i < 101; i++) row()])),
        AiBlockError.tooManyRows,
      );
      expect(errorOf('x' * 100001), AiBlockError.tooBig);
      expect(errorOf('$json y además $json'), AiBlockError.severalBlocks);
      final broken = json.replaceFirst('}]}', '},]}');
      expect(errorOf(broken), AiBlockError.invalid);
      // Nothing is read if a part can not be
      expect(errorOf('$json y además $broken'), AiBlockError.invalid);
      expect(errorOf('{"movimientos":"ninguno"}'), AiBlockError.invalid);
    });
  });

  group('what is pasted', () {
    test('waits in the inbox, and nothing is saved', () async {
      final pending = await pasteOne(
        row(cuenta: 'efectivo (USD)', categoria: 'comida', nota: 'Con Ana'),
      );

      expect(pending.status, 'pending');
      expect(pending.channel, CaptureChannel.ai.dbValue);
      expect(pending.type, 'E');
      expect(pending.amount, 12.5);
      expect(pending.accountId, 'Efectivo');
      expect(pending.proposedCategoryId, 'Comida');
      expect(pending.counterpartyName, 'Almuerzo');
      expect(pending.bankRef, startsWith('ai:'));
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(
        pending.date,
        DateTime(yesterday.year, yesterday.month, yesterday.day, 12),
      );
      expect(await savedTransactions(), isEmpty);
    });

    test('of today has just happened', () async {
      final before = DateTime.now();

      final pending = await pasteOne(row(fecha: day(0)));

      // The database keeps whole seconds
      expect(
        pending.date.difference(before).abs(),
        lessThan(const Duration(seconds: 2)),
      );
    });

    test('keeps empty what does not clearly match', () async {
      await addAccount('Ahorro', type: AccountType.saving);
      await addAccount('Caja A');
      await addAccount('caja a');

      for (final movement in [
        row(cuenta: 'Cartera', categoria: 'Antojos'),
        // Two accounts with that name
        row(cuenta: 'CAJA A', importe: 1, categoria: 'Sueldo'),
        // A saving account only takes transfers
        row(cuenta: 'Ahorro', importe: 2, categoria: null),
        row(cuenta: null, importe: 3, categoria: null),
      ]) {
        final pending = await pasteOne(movement);

        expect(pending.accountId, isNull, reason: '$movement');
        expect(pending.proposedCategoryId, isNull, reason: '$movement');
      }
    });

    test('knows the accounts by the names told to the AI', () async {
      await const AiChoices(
        nicknames: {'Banco de Venezuela': 'El banco'},
      ).save();

      final pending = await pasteOne(
        row(cuenta: 'el banco (VES)', moneda: 'VES'),
      );

      expect(pending.accountId, 'Banco de Venezuela');
    });

    test('an account left out does not take what is of another', () async {
      await addAccount('Banesco');
      await addAccount('Banesco 5678');
      await addAccount('BDV 0102');
      await addAccount('BDV 0134');
      await addAccount('Visa 9999');
      await const AiChoices(
        excludedAccounts: {'Banesco 5678', 'BDV 0134', 'Visa 9999'},
      ).save();

      expect(
        {
          for (final said in [
            'Banesco',
            'BDV (USD)',
            // Left out, it is only known by its very name
            'BDV 0134',
            'Visa',
          ])
            said: (await pasteOne(row(cuenta: said))).accountId,
        },
        {
          'Banesco': 'Banesco',
          'BDV (USD)': 'BDV 0102',
          'BDV 0134': 'BDV 0134',
          'Visa': null,
        },
      );
    });

    test('tells apart an account renamed from one with its numbers', () async {
      await addAccount('BDV 0102');
      await addAccount('BDV 0134');
      await const AiChoices(nicknames: {'BDV 0134': 'BDV dos'}).save();

      expect((await pasteOne(row(cuenta: 'BDV'))).accountId, 'BDV 0102');
      expect((await pasteOne(row(cuenta: 'BDV dos'))).accountId, 'BDV 0134');
    });

    test('what is left of a currency alone names no account', () async {
      await addAccount('0102-0000-00-0000000001');

      expect((await pasteOne(row(cuenta: '(USD)'))).accountId, isNull);
    });

    test('what arrives and can not be read is not what was sent', () async {
      await addAccount('Otra', iniValue: 0);
      Future<PendingImportInDB> transfer(double sent, Object? arrives) =>
          pasteOne(
            row(
              tipo: 'transferencia',
              importe: sent,
              destino: 'Otra',
              importeDestino: arrives,
            ),
          );

      final unread = [
        await transfer(100, '97,00'),
        await transfer(101, '97 USD'),
        await transfer(102, 0),
        await transfer(103, -97),
      ];
      final unsaid = [await transfer(104, null), await transfer(105, ' ')];
      // Of what is not a transfer, the field does not matter
      final expense = await pasteOne(row(importe: 106, importeDestino: 0));

      expect(unread.map((p) => p.valueInDestiny), [null, null, null, null]);
      expect(unsaid.map((p) => p.valueInDestiny), [104, 105]);
      expect(unread.map(isAiReceivedUnclear), [true, true, true, true]);
      expect(isAiReceivedUnclear(expense), isFalse);
      final plan = await batch.plan([for (final p in unread) p.id]);
      expect(plan.skipped, {SkipReason.noDestination: 4});
    });

    test('an amount that may be in thousands is not read', () async {
      final result = await paste([
        row(importe: '1.500'),
        row(importe: '12.500'),
        row(importe: '0.500'),
        row(importe: '1234.500'),
      ]);

      expect(result.rejected.map((r) => r.error), [
        AiRowError.amount,
        AiRowError.amount,
      ]);
      expect(
        [for (final id in result.added) (await proposalById(id)).amount]
          ..sort(),
        [0.5, 1234.5],
      );
    });

    test('long texts are cut between characters', () async {
      // Each of these emojis takes two units
      final concept = '${'a' * 199}\u{1F600}';
      final note = '${'b' * 499}\u{1F600}';

      final pending = await pasteOne(
        row(concepto: '$concept fin', nota: '$note fin'),
      );

      expect(pending.counterpartyName, concept);
      expect(aiNoteOf(pending), note);
    });

    test('only the fields of the format are kept, with plain values', () async {
      // Written again with indentation, each level would take more space
      final deep = '${'[' * 20000}${']' * 20000}';
      final text =
          '{"v":1,"movimientos":[{"tipo":"gasto","importe":1,"moneda":"USD",'
          '"fecha":"${day(1)}","nota":$deep,"otro":$deep}]}';

      final result = await AiPasteImport.instance.import(text);

      final pending = await proposalById(result.added.single);
      expect(jsonDecode(pending.rawText), {
        'tipo': 'gasto',
        'importe': 1,
        'moneda': 'USD',
        'fecha': day(1),
        'nota': '…',
      });
      expect(aiNoteOf(pending), '…');
    });

    test('does not tell which accounts are hidden', () async {
      await addAccount('Secreta', type: AccountType.saving);
      await enableHiddenMode();
      addTearDown(() => HiddenModeService.instance.disableHiddenMode('123456'));

      final pending = await pasteOne(
        row(tipo: 'transferencia', destino: 'Secreta'),
      );

      expect(pending.accountId, 'Efectivo');
      expect(pending.receivingAccountId, isNull);
    });

    test('leaves out what can not be a movement, and says why', () async {
      await addAccount('Vieja');
      await (db.update(db.accounts)..where((a) => a.id.equals('Vieja'))).write(
        AccountsCompanion(closingDate: Value(DateTime(2021))),
      );

      final result = await paste([
        row(tipo: 'pago'),
        row(importe: '1.234,50'),
        row(importe: -5),
        row(importe: 0),
        row(moneda: 'XXX'),
        row(moneda: null),
        row(fecha: '31-12-2025'),
        row(fecha: '2025-02-30'),
        row(fecha: day(-1)),
        row(cuenta: 'Vieja (USD)'),
        'nada',
        row(importe: '7'),
      ]);

      expect(result.found, 12);
      expect(result.added, hasLength(1));
      expect(result.rejected.map((r) => r.error), [
        AiRowError.type,
        AiRowError.amount,
        AiRowError.amount,
        AiRowError.amount,
        AiRowError.currency,
        AiRowError.currency,
        AiRowError.date,
        AiRowError.date,
        AiRowError.futureDate,
        AiRowError.closedAccount,
        AiRowError.type,
      ]);
      expect((await proposalById(result.added.single)).amount, 7);
    });

    test('two equal rows are two movements', () async {
      final result = await paste([row(), row()]);

      expect(await statuses(result), ['pending', 'pending']);
      // Both can be confirmed at once
      final plan = await batch.plan(result.added);
      expect(plan.ready, hasLength(2));
      await batch.confirm(plan.ready);
      expect(await balanceOf('Efectivo'), 100 - 25);
    });

    test('pasted twice it is not added twice', () async {
      final first = await paste([row(), row()]);

      var again = await paste([row(), row()]);
      expect(again.added, isEmpty);
      expect(again.alreadyThere, 2);

      // Neither when it was already confirmed or rejected
      await batch.confirm((await batch.plan([first.added.first])).ready);
      await batch.discard([first.added.last]);
      again = await paste([row(), row()]);
      expect(again.added, isEmpty);
      expect(again.alreadyThere, 2);

      // Nor when only the transaction is left
      await db.delete(db.pendingImports).go();
      again = await paste([row(), row()]);
      expect(again.added, hasLength(1));
      expect(again.alreadyThere, 1);
    });

    test('another movement written like one there can be added', () async {
      final first = await paste([row()]);
      await batch.confirm((await batch.plan(first.added)).ready);
      // A second lunch, told in the same words
      final again = await paste([row()]);
      expect(again.added, isEmpty);

      await AiPasteImport.instance.addAgain(again.repeated);

      final rows = await proposals();
      expect(rows.map((p) => p.status), ['confirmed', 'duplicate']);
      final copy = rows.last;
      await confirmAs(copy, account: 'Efectivo', category: 'Comida');
      expect(await balanceOf('Efectivo'), 100 - 25);
      // The mark to tell them apart is not in the notes
      final notes = (await savedTransactions()).map((t) => t.notes);
      expect(notes.toSet(), hasLength(1));
      // Also alone, the added one is known
      await (db.delete(
        db.pendingImports,
      )..where((p) => p.id.equals(first.added.single))).go();
      await db.delete(db.transactions).go();
      expect((await paste([row()])).alreadyThere, 1);
    });

    test('rewritten by the AI, what was there is only marked', () async {
      await paste([row()]);

      final result = await paste([row(), row(concepto: 'Cena', importe: 3)]);

      // Another block: nothing is dropped, the user decides
      expect(await statuses(result), ['duplicate', 'pending']);
      final plan = await batch.plan(result.added);
      expect(plan.skipped, {SkipReason.possibleDuplicate: 1});
    });

    test('a category that the AI did not write is learned', () async {
      await addCategory('Antojos', type: CategoryType.E);
      final before = await pasteOne(
        row(concepto: 'Panaderia Uno', fecha: day(3)),
      );
      await confirmAs(before, account: 'Efectivo', category: 'Antojos');

      final unsaid = await pasteOne(
        row(concepto: 'Panaderia Uno', categoria: null, importe: 2),
      );
      final said = await pasteOne(row(concepto: 'Panaderia Uno', importe: 3));

      final ready = (await batch.plan([unsaid.id, said.id])).ready;
      expect(
        {for (final item in ready) item.amount: item.categoryId},
        {2: 'Antojos', 3: 'Comida'},
      );
    });

    test('the account that the AI did not write is not guessed', () async {
      final before = await pasteOne(
        row(concepto: 'Panaderia Uno', fecha: day(3)),
      );
      await confirmAs(before, account: 'Efectivo', category: 'Comida');

      final unsaid = await pasteOne(
        row(concepto: 'Panaderia Uno', cuenta: null, importe: 2),
      );

      final plan = await batch.plan([unsaid.id]);
      expect(plan.skipped, {SkipReason.noAccount: 1});
    });
  });

  group('the same movement told by the bank', () {
    final at = DateTime.now().subtract(const Duration(days: 1));
    final morning = DateTime(at.year, at.month, at.day, 7, 30);

    Map<String, Object?> payment() => row(
      importe: 42,
      moneda: 'VES',
      cuenta: 'Banco de Venezuela',
      fecha: day(1),
    );

    test('before it is pasted, it is marked', () async {
      await captureBankPayment(
        catchUpCapture(),
        '200000000002',
        at: morning,
        amount: 42,
      );
      expect((await proposals()).single.status, 'pending');

      final result = await paste([payment()]);

      expect(await statuses(result), ['duplicate']);
    });

    test('after it is pasted, it is marked', () async {
      await paste([payment()]);

      // Hours away, and with a reference of its own
      await captureBankPayment(
        catchUpCapture(),
        '200000000002',
        at: morning,
        amount: 42,
      );

      final captured = (await proposals()).singleWhere(
        (p) => p.channel == 'notification',
      );
      expect(captured.status, 'duplicate');
    });

    test('after it is pasted and confirmed, it is marked', () async {
      final pasted = await paste([payment()]);
      await batch.confirm((await batch.plan(pasted.added)).ready);
      expect(await savedTransactions(), hasLength(1));

      await captureBankPayment(
        catchUpCapture(),
        '200000000002',
        at: morning,
        amount: 42,
      );

      final captured = (await proposals()).singleWhere(
        (p) => p.channel == 'notification',
      );
      expect(captured.status, 'duplicate');
    });

    test('after the AI one comes from another device, it is marked', () async {
      final pasted = await paste([payment()]);
      await batch.confirm((await batch.plan(pasted.added)).ready);
      // The other device only gets the transaction
      await db.delete(db.pendingImports).go();

      await captureBankPayment(
        catchUpCapture(),
        '200000000002',
        at: morning,
        amount: 42,
      );

      expect((await proposals()).single.status, 'duplicate');
    });

    test('of another day, it is not marked', () async {
      await paste([payment()]);

      await captureBankPayment(
        catchUpCapture(),
        '200000000002',
        at: morning.subtract(const Duration(days: 3)),
        amount: 42,
      );

      expect((await proposals()).map((p) => p.status), ['pending', 'pending']);
    });

    test('written by hand that day, it is marked', () async {
      await addTransaction(
        'hand',
        -42,
        account: 'Banco de Venezuela',
        date: DateTime(at.year, at.month, at.day, 23),
      );

      final result = await paste([payment()]);

      expect(await statuses(result), ['duplicate']);
    });

    test('confirmed from the bank first, it is not saved twice', () async {
      final result = await paste([payment()]);
      await captureBankPayment(
        catchUpCapture(),
        '200000000002',
        at: morning,
        amount: 42,
      );
      final captured = (await proposals()).singleWhere(
        (p) => p.channel == 'notification',
      );
      // Marked, but the user can confirm it from its page
      await confirmAs(captured, account: 'Banco de Venezuela');

      final plan = await batch.plan(result.added);

      expect(plan.skipped, {SkipReason.possibleDuplicate: 1});
    });

    test(
      'confirmed as pasted first, the bank one is not saved twice',
      () async {
        final captured = await addCaptured(
          amount: 42,
          currency: 'VES',
          account: 'Banco de Venezuela',
          ref: '200000000002',
          date: morning,
        );
        final result = await paste([payment()]);
        final pasted = await proposalById(result.added.single);
        await confirmAs(pasted, account: 'Banco de Venezuela');

        final plan = await batch.plan([captured.id]);

        expect(plan.skipped, {SkipReason.possibleDuplicate: 1});
      },
    );

    test('confirmed in the meantime, it is not saved twice', () async {
      final result = await paste([payment()]);
      await addTransaction(
        'hand',
        -42,
        account: 'Banco de Venezuela',
        date: DateTime(at.year, at.month, at.day, 23),
      );

      final plan = await batch.plan(result.added);

      expect(plan.skipped, {SkipReason.possibleDuplicate: 1});
    });
  });

  group('with a corrected balance', () {
    Future<DateTime> correct(String account, DateTime date) async =>
        (await BalanceCorrectionService.instance.add(
          account,
          80,
          date: date,
        )).date;

    /// Confirms what was pasted, and the balances of the accounts after it
    Future<Map<String, double>> confirm(
      AiPasteResult result, [
      List<String> accounts = const ['Efectivo'],
    ]) async {
      final plan = await batch.plan(result.added);
      expect(plan.ready, hasLength(result.added.length));
      await batch.confirm(plan.ready);

      return {
        for (final account in accounts) account: await balanceOf(account),
      };
    }

    test('what has no time and is of its day is already in it', () async {
      final now = DateTime.now();
      await correct('Efectivo', now);
      final result = await paste([
        row(fecha: day(0)),
        row(fecha: day(1)),
        // A time that has not come yet is made up
        row(fecha: '${day(0)} 23:59', importe: 2),
      ]);

      expect(await confirm(result), {'Efectivo': 80});
    });

    test('also when it was corrected earlier in the day of the row', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final at = await correct(
        'Efectivo',
        DateTime(yesterday.year, yesterday.month, yesterday.day, 8),
      );

      final pending = await pasteOne(row(fecha: day(1)));

      expect(pending.date.isAfter(at), isFalse);
      expect(
        await confirm(
          AiPasteResult(
            found: 1,
            added: [pending.id],
            alreadyThere: 0,
            repeated: [],
            rejected: [],
          ),
        ),
        {'Efectivo': 80},
      );
    });

    test('any account can be the one that was not said', () async {
      final at = await correct('Efectivo', DateTime.now());

      final pending = await pasteOne(row(fecha: day(0), cuenta: null));

      expect(pending.accountId, isNull);
      expect(pending.date.isAfter(at), isFalse);
    });

    test('also when it is saved in another account than the named', () async {
      await addAccount('Zelle', iniValue: 100);
      await correct('Zelle', DateTime.now());
      final pending = await pasteOne(row(fecha: day(0)));

      await confirmAs(pending, account: 'Zelle');

      expect(await balanceOf('Zelle'), 80);
    });

    test('a later time or a later day counts', () async {
      final now = DateTime.now();
      await correct('Efectivo', now.subtract(const Duration(days: 2)));
      final result = await paste([
        row(fecha: day(0), importe: 5),
        row(fecha: day(1), importe: 3),
      ]);

      expect(await confirm(result), {'Efectivo': 72});
    });
  });

  group('what has to be looked at', () {
    test('a date before the account was opened', () async {
      await addAccount('Nueva', date: DateTime.now());

      final pending = await pasteOne(row(cuenta: 'Nueva'));

      expect(pending.accountId, 'Nueva');
      final plan = await batch.plan([pending.id]);
      expect(plan.skipped, {SkipReason.beforeOpening: 1});
    });

    test('another currency than the one of the account', () async {
      // Often what was paid in bolivars is told in dollars
      final pending = await pasteOne(row(cuenta: 'Banco de Venezuela'));

      final plan = await batch.plan([pending.id]);

      expect(plan.ready, isEmpty);
      expect(plan.skipped, {SkipReason.otherCurrency: 1});
    });

    test('a transfer between currencies without what arrived', () async {
      final pending = await pasteOne(
        row(
          tipo: 'transferencia',
          destino: 'Banco de Venezuela',
          importeDestino: 12.5,
        ),
      );

      expect(pending.valueInDestiny, isNull);
      final plan = await batch.plan([pending.id]);
      expect(plan.skipped, {SkipReason.noDestination: 1});
    });

    test('a transfer is saved with what arrives, and its note', () async {
      await addAccount('Otra', iniValue: 0);
      final result = await paste([
        row(tipo: 'transferencia', destino: 'Otra', nota: 'ref=1 ya'),
        row(
          tipo: 'transferencia',
          importe: 10,
          destino: 'Banco de Venezuela',
          importeDestino: 500,
        ),
      ]);

      final plan = await batch.plan(result.added);
      expect(plan.ready, hasLength(2));
      await batch.confirm(plan.ready);

      expect(await balanceOf('Otra'), 12.5);
      expect(await balanceOf('Banco de Venezuela'), 90500);
      expect(await balanceOf('Efectivo'), 100 - 22.5);
      final notes = (await savedTransactions()).map((t) => t.notes);
      expect(
        notes,
        contains(
          matches(r'^\[auto:ai:clipboard\] ref=ai:\w{16}:0 \| ref 1 ya$'),
        ),
      );
    });
  });
}
