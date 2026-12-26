import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/profiles/bdv_notif_profile.dart';

void main() {
  late BdvNotifProfile profile;

  setUp(() {
    profile = BdvNotifProfile();
  });

  RawCaptureEvent makeEvent(
    String rawText, {
    String sender = 'com.bancodevenezuela.bdvdigital',
  }) {
    return RawCaptureEvent(
      rawText: rawText,
      sender: sender,
      receivedAt: DateTime(2026, 4, 15, 14, 30),
      channel: CaptureChannel.notification,
    );
  }

  group('BdvNotifProfile metadata', () {
    test('bankName is Banco de Venezuela', () {
      expect(profile.bankName, 'Banco de Venezuela');
    });

    test('accountMatchName is Banco de Venezuela', () {
      expect(profile.accountMatchName, 'Banco de Venezuela');
    });

    test('channel is notification', () {
      expect(profile.channel, CaptureChannel.notification);
    });

    test('knownSenders contains at least one package placeholder', () {
      expect(profile.knownSenders, isNotEmpty);
      expect(profile.knownSenders, contains('com.bancodevenezuela.bdvdigital'));
    });

    test('profileVersion is 2', () {
      expect(profile.profileVersion, 2);
    });
  });

  group('BdvNotifProfile — Transferencia BDV recibida (income VES)', () {
    test('Fixture: Transferencia recibida por Bs.250.000,00', () async {
      const title = 'Transferencia BDV recibida';
      const body =
          '"Recibiste una transferencia BDV de MARIA GOMEZ DIAZ PRUEBA por Bs.250.000,00 bajo el número de operación 010000000008"';
      final event = makeEvent('$title\n$body');

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 250000.00);
      expect(proposal.currencyId, 'VES');
      expect(proposal.type, TransactionType.income);
      expect(proposal.bankRef, '010000000008');
      expect(proposal.counterpartyName, 'MARIA GOMEZ DIAZ PRUEBA');
      expect(proposal.confidence, 0.95);
      expect(proposal.channel, CaptureChannel.notification);
      expect(proposal.accountId, 'acc-bdv');
      expect(proposal.parsedBySender, 'bdv_notif_v2_dynamic');
    });
  });

  group('BdvNotifProfile — PagomóvilBDV recibido Format A (income VES)', () {
    test('Fixture: Pagomovil recibido with accent on title', () async {
      const title = 'PagomóvilBDV recibido'; // WITH accent
      const body =
          'Recibiste un PagomovilBDV de JUAN CARLOS PEREZ PRUEBA por Bs.50,00 bajo el numero de operacion 000000000009';
      final event = makeEvent('$title\n$body');

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 50.00);
      expect(proposal.currencyId, 'VES');
      expect(proposal.type, TransactionType.income);
      expect(proposal.bankRef, '000000000009');
      expect(proposal.counterpartyName, 'JUAN CARLOS PEREZ PRUEBA');
      expect(proposal.confidence, 0.95);
      expect(proposal.channel, CaptureChannel.notification);
      expect(proposal.accountId, 'acc-bdv');
      expect(proposal.parsedBySender, 'bdv_notif_v2_dynamic');
    });

    test(
      'Fixture: Pagomovil recibido WITHOUT accent on title (Format A body)',
      () async {
        const title = 'PagomovilBDV recibido'; // WITHOUT accent
        const body =
            'Recibiste un PagomovilBDV de JUAN CARLOS PEREZ PRUEBA por Bs.50,00 bajo el numero de operacion 000000000009';
        final event = makeEvent('$title\n$body');

        final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

        expect(proposal, isNotNull);
        expect(proposal!.amount, 50.00);
        expect(proposal.counterpartyName, 'JUAN CARLOS PEREZ PRUEBA');
        expect(proposal.bankRef, '000000000009');
        expect(proposal.parsedBySender, 'bdv_notif_v2_dynamic');
      },
    );
  });

  group('BdvNotifProfile — PagomovilBDV recibido Format B (income VES)', () {
    test('Fixture: Pagomovil recibido SMS-style with phone number', () async {
      const title = 'PagomovilBDV recibido'; // WITHOUT accent
      const body =
          'Recibiste un PagomovilBDV por Bs.100,00 del 0412-0000005 Ref: 100000000010 en fecha 09-04-26 hora: 09:10.';
      final event = makeEvent('$title\n$body');

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 100.00);
      expect(proposal.currencyId, 'VES');
      expect(proposal.type, TransactionType.income);
      expect(proposal.bankRef, '100000000010');
      expect(proposal.counterpartyName, '0412-0000005');
      expect(proposal.confidence, 0.95);
      expect(proposal.channel, CaptureChannel.notification);
      expect(proposal.date, DateTime(2026, 4, 9, 9, 10));
      expect(proposal.accountId, 'acc-bdv');
      expect(proposal.parsedBySender, 'bdv_notif_v2_dynamic');
    });

    test('Fixture: Format B with accented title', () async {
      const title = 'PagomóvilBDV recibido'; // WITH accent
      const body =
          'Recibiste un PagomovilBDV por Bs.15.500,00 del 0412-0000001 Ref: 100000000005 en fecha 12-03-26 hora: 10:05.';
      final event = makeEvent('$title\n$body');

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 15500.00);
      expect(proposal.counterpartyName, '0412-0000001');
      expect(proposal.bankRef, '100000000005');
      expect(proposal.date, DateTime(2026, 3, 12, 10, 5));
      expect(proposal.parsedBySender, 'bdv_notif_v2_dynamic');
    });
  });

  group('BdvNotifProfile — BiopagoBDV sin contacto (expense VES)', () {
    test('Fixture: Pago sin contacto por Bs. 4.500,00', () async {
      const title = 'Operaciones por Punto de venta / BiopagoBDV';
      const body =
          'Pago sin contacto realizado en punto de venta por Bs. 4.500,00, bajo el #4321, disp. 100.000,50 el 06-04-26 a las 15:20.';
      final event = makeEvent('$title\n$body');

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 4500.00);
      expect(proposal.currencyId, 'VES');
      expect(proposal.type, TransactionType.expense);
      expect(proposal.bankRef, '#4321');
      expect(proposal.counterpartyName, isNull);
      // Dynamic parser: bankRef + type detected → 0.95
      expect(proposal.confidence, 0.95);
      expect(proposal.channel, CaptureChannel.notification);
      expect(proposal.date, DateTime(2026, 4, 6, 15, 20));
      expect(proposal.parsedBySender, 'bdv_notif_v2_dynamic');
    });
  });

  group('BdvNotifProfile — Tarjeta Internacional USD (expense USD)', () {
    test('Fixture: Pago con tarjeta internacional por \$.300,00', () async {
      const title = 'Pago en linea con tu Tarjeta Internacional';
      const body =
          'Operacion en linea con tu Tarjeta Internacional #1234 por \$.300,00 el 06-04-26 a las 12:10. Inf. 0500-0000000';
      final event = makeEvent('$title\n$body');

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 300.00);
      expect(proposal.currencyId, 'USD');
      expect(proposal.type, TransactionType.expense);
      // The digits of the card are not a reference
      expect(proposal.bankRef, isNull);
      expect(proposal.counterpartyName, isNull);
      expect(proposal.confidence, 0.85);
      expect(proposal.channel, CaptureChannel.notification);
      expect(proposal.date, DateTime(2026, 4, 6, 12, 10));
      expect(proposal.parsedBySender, 'bdv_notif_v2_dynamic');
    });
  });

  group('BdvNotifProfile — Negative tests (should return null)', () {
    test('Unknown title with no amount returns null', () async {
      final event = makeEvent('Promoción BDV\nTenemos una oferta para ti...');
      expect(await profile.tryParse(event, accountId: 'acc-bdv'), isNull);
    });

    test('Known title but body has no amount returns null', () async {
      final event = makeEvent('Transferencia BDV recibida\nMensaje corrupto');
      expect(await profile.tryParse(event, accountId: 'acc-bdv'), isNull);
    });

    test('Empty string returns null', () async {
      final event = makeEvent('');
      expect(await profile.tryParse(event, accountId: 'acc-bdv'), isNull);
    });

    test('Only title, no newline returns null', () async {
      final event = makeEvent('Transferencia BDV recibida');
      expect(await profile.tryParse(event, accountId: 'acc-bdv'), isNull);
    });

    test('Title with empty body returns null', () async {
      final event = makeEvent('Transferencia BDV recibida\n');
      expect(await profile.tryParse(event, accountId: 'acc-bdv'), isNull);
    });
  });

  group('BdvNotifProfile — Dynamic parser: unknown titles with amounts', () {
    test('New notification format with amount is still parsed', () async {
      // A hypothetical new BDV notification format we haven't seen before
      final event = makeEvent(
        'Nuevo tipo de operación\n'
        'Se realizó un débito por Bs. 1.500,00 en tu cuenta.',
      );

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      // Should NOT be null — amount was found
      expect(proposal, isNotNull);
      expect(proposal!.amount, 1500.00);
      expect(proposal.currencyId, 'VES');
      // "realizó" matches expense keyword "realiz" prefix — but actually
      // the regex is "realizado|realizada|realizaste", not "realizó"
      // No keywords match → default to expense
      expect(proposal.type, TransactionType.expense);
      // No ref, no counterparty
      expect(proposal.bankRef, isNull);
      expect(proposal.counterpartyName, isNull);
      // Only amount → 0.70
      expect(proposal.confidence, 0.70);
    });

    test(
      'Unknown title with income keyword and amount is parsed as income',
      () async {
        final event = makeEvent(
          'Alerta BDV\n'
          'Has recibido un abono por Bs. 200,00.',
        );

        final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

        expect(proposal, isNotNull);
        expect(proposal!.amount, 200.00);
        expect(proposal.currencyId, 'VES');
        // "recibido" matches income keyword
        expect(proposal.type, TransactionType.income);
        // No ref → confidence 0.85
        expect(proposal.confidence, 0.85);
      },
    );
  });

  group('BdvNotifProfile — amounts and types', () {
    Future<TransactionProposal?> parse(String body) =>
        profile.tryParse(makeEvent('Aviso BDV\n$body'), accountId: 'a');

    test('amounts are read whole or not at all', () async {
      for (final (text, amount) in [
        ('Bs. 1,234.56', 1234.56),
        ('Bs. 1.234,56', 1234.56),
        ('Bs. 5.000', 5000),
        ('Bs 5.000,00', 5000),
        ('Bs. 1.234.567,89', 1234567.89),
        ('Bs. 500', 500),
      ]) {
        final proposal = await parse('Pago realizado por $text Ref: 99');
        expect(proposal?.amount, amount, reason: text);
      }
    });

    test('money that comes in is an income', () async {
      for (final body in [
        'Se acredito un abono a tu cuenta por Bs. 500,00 Ref: 99',
        'Se acreditó Bs. 500,00 Ref: 99',
        'Depósito por Bs. 500,00 Ref: 99',
        'Te transfirieron Bs. 500,00 Ref: 99',
      ]) {
        expect((await parse(body))?.type, TransactionType.income, reason: body);
      }
    });

    test('who receives is not the one who pays', () async {
      for (final (body, type) in [
        (
          'Recibiste una transferencia realizada por JUAN PRUEBA por Bs. 1,00',
          TransactionType.income,
        ),
        (
          'Recibiste un pago por punto de venta por Bs. 1,00',
          TransactionType.income,
        ),
        ('Has recibido un pago realizado por Bs. 1,00', TransactionType.income),
        (
          'Pago realizado por Bs. 1,00, abonado al comercio',
          TransactionType.expense,
        ),
        (
          'Transferencia realizada y recibida por el comercio por Bs. 1,00',
          TransactionType.expense,
        ),
        ('Transferencia enviada por Bs. 1,00', TransactionType.expense),
      ]) {
        expect((await parse(body))?.type, type, reason: body);
      }
    });

    test('a payment that failed is not a movement', () async {
      for (final body in [
        'Tu operacion por Bs. 500,00 fue RECHAZADA por saldo insuficiente',
        'Transferencia por Bs. 500,00 no procesada',
        'Pago fallido por Bs. 500,00',
      ]) {
        final result = await profile.tryParseWithDetails(
          makeEvent('Aviso BDV\n$body'),
          accountId: 'a',
        );
        expect(result.transaction, isNull, reason: body);
        expect(result.understood, isTrue, reason: body);
      }
    });

    test('the balance is never the amount of a movement', () async {
      expect(await parse('Su saldo disponible es Bs. 9.000,00'), isNull);

      final proposal = await parse(
        'Saldo disponible Bs. 9.000,00. Pago realizado por Bs. 100,00',
      );
      expect(proposal?.amount, 100);
    });

    test('a word before the amount does not hide the movement', () async {
      for (final (body, type) in [
        (
          'Recarga de saldo realizada por Bs. 500,00 Ref: 123456789',
          TransactionType.expense,
        ),
        (
          'Pago sin contacto realizado con tu dispositivo por Bs. 500,00',
          TransactionType.expense,
        ),
        (
          'Se acredito en tu saldo la suma de Bs. 500,00',
          TransactionType.income,
        ),
        ('Cobro de comision realizado por Bs. 500,00', TransactionType.expense),
      ]) {
        final proposal = await parse(body);
        expect((proposal?.amount, proposal?.type), (500, type), reason: body);
        expect(proposal!.confidence, greaterThan(0.8), reason: body);
      }
    });

    test('an amount that may be another one has to be reviewed', () async {
      for (final body in [
        'Cobro de comision Bs. 500,00',
        'Recarga de saldo: Bs. 500,00',
        'Con tu saldo disponible realizaste un pago por Bs. 500,00',
      ]) {
        final proposal = await parse(body);
        expect(proposal?.amount, 500, reason: body);
        expect(proposal!.confidence, 0.5, reason: body);
      }

      // There is a better one
      final proposal = await parse(
        'Comision: Bs. 5,00. Pago realizado por Bs. 100,00',
      );
      expect((proposal?.amount, proposal?.confidence), (100, 0.85));
    });

    test('a balance without the amount of the movement is nothing', () async {
      for (final body in [
        'Pago sin contacto realizado. Saldo disponible: Bs. 9.000,00',
        'Pago sin contacto realizado, disp. Bs. 9.000,00',
        'Pago recibido. Tu nuevo saldo es de Bs. 9.000,00',
      ]) {
        expect(await parse(body), isNull, reason: body);
      }
    });

    test('a guessed type never gets a high confidence', () async {
      final proposal = await parse('Operacion por Bs. 500,00 Ref: 99');
      expect(proposal!.confidence, lessThanOrEqualTo(0.70));
    });

    test('a reversal has to be reviewed', () async {
      final proposal = await parse(
        'Reverso de pago realizado por Bs. 500,00 Ref: 99',
      );
      expect(proposal!.type, TransactionType.income);
      expect(proposal.confidence, lessThan(0.6));
    });
  });

  group('BdvNotifProfile — accountId passthrough', () {
    test('null accountId is preserved in proposal', () async {
      const title = 'Transferencia BDV recibida';
      const body =
          '"Recibiste una transferencia BDV de MARIA GOMEZ DIAZ PRUEBA por Bs.250.000,00 bajo el número de operación 010000000008"';
      final event = makeEvent('$title\n$body');

      final proposal = await profile.tryParse(event, accountId: null);
      expect(proposal, isNotNull);
      expect(proposal!.accountId, isNull);
    });
  });
}
