import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/auto_import/profiles/bdv_sms_profile.dart';

void main() {
  late BdvSmsProfile profile;

  setUp(() {
    profile = BdvSmsProfile();
  });

  RawCaptureEvent makeEvent(String rawText, {String sender = '2661'}) {
    return RawCaptureEvent(
      rawText: rawText,
      sender: sender,
      receivedAt: DateTime.now(),
      channel: CaptureChannel.sms,
    );
  }

  group('BdvSmsProfile metadata', () {
    test('bankName is Banco de Venezuela', () {
      expect(profile.bankName, 'Banco de Venezuela');
    });

    test('accountMatchName is Banco de Venezuela', () {
      expect(profile.accountMatchName, 'Banco de Venezuela');
    });

    test('channel is sms', () {
      expect(profile.channel, CaptureChannel.sms);
    });

    test('knownSenders contains 2661 and 2662', () {
      expect(profile.knownSenders, contains('2661'));
      expect(profile.knownSenders, contains('2662'));
    });

    test('profileVersion is 1', () {
      expect(profile.profileVersion, 1);
    });
  });

  group('BdvSmsProfile — Pagomovil recibido (positive tests)', () {
    test('Fixture 1: Bs.11.000,00 sin espacio tras Bs.', () async {
      final event = makeEvent(
        'Recibiste un PagomovilBDV por Bs.11.000,00 del 0412-0000001 Ref: 100000000001 en fecha: 10-03-26 hora: 08:15.',
      );

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 11000.0);
      expect(proposal.currencyId, 'VES');
      expect(proposal.type, TransactionType.income);
      expect(proposal.counterpartyName, '0412-0000001');
      expect(proposal.bankRef, '100000000001');
      expect(proposal.date, DateTime(2026, 3, 10, 8, 15));
      expect(proposal.confidence, greaterThanOrEqualTo(0.9));
      expect(proposal.channel, CaptureChannel.sms);
      expect(proposal.accountId, 'acc-bdv');
      expect(proposal.parsedBySender, 'bdv_sms_v1_pagomovil_recibido');
    });

    test('Fixture 2: Bs. 210,00 con espacio tras Bs., fecha 2023', () async {
      final event = makeEvent(
        'Recibiste un PagomovilBDV por Bs. 210,00 del 0412-0000002 Ref: 000000000002 en fecha: 05-10-23 hora: 11:20',
      );

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 210.0);
      expect(proposal.currencyId, 'VES');
      expect(proposal.type, TransactionType.income);
      expect(proposal.counterpartyName, '0412-0000002');
      expect(proposal.bankRef, '000000000002');
      expect(proposal.date, DateTime(2023, 10, 5, 11, 20));
      expect(proposal.confidence, greaterThanOrEqualTo(0.9));
    });

    test('Fixture 3: Bs. 900,00 con espacio, fecha 2025', () async {
      final event = makeEvent(
        'Recibiste un PagomovilBDV por Bs. 900,00 del 0412-0000001 Ref: 000000000003 en fecha: 14-01-25 hora: 16:40',
      );

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 900.0);
      expect(proposal.currencyId, 'VES');
      expect(proposal.type, TransactionType.income);
      expect(proposal.counterpartyName, '0412-0000001');
      expect(proposal.bankRef, '000000000003');
      expect(proposal.date, DateTime(2025, 1, 14, 16, 40));
      expect(proposal.confidence, greaterThanOrEqualTo(0.9));
    });
  });

  group('BdvSmsProfile — 2662 positivos (Pagomovil recibido)', () {
    test('Fixture 2662-1: Bs. 30,00 con espacio, fecha con ":"', () async {
      final event = makeEvent(
        'Recibiste un PagomovilBDV por Bs. 30,00 del 0412-0000002 Ref: 000000000004 en fecha: 08-10-23 hora: 09:30',
        sender: '2662',
      );

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 30.0);
      expect(proposal.currencyId, 'VES');
      expect(proposal.type, TransactionType.income);
      expect(proposal.counterpartyName, '0412-0000002');
      expect(proposal.bankRef, '000000000004');
      expect(proposal.date, DateTime(2023, 10, 8, 9, 30));
      expect(proposal.confidence, greaterThanOrEqualTo(0.9));
      expect(proposal.channel, CaptureChannel.sms);
    });

    test('Fixture 2662-2: Bs.15.500,00 sin espacio, fecha SIN ":"', () async {
      final event = makeEvent(
        'Recibiste un PagomovilBDV por Bs.15.500,00 del 0412-0000001 Ref: 100000000005 en fecha 12-03-26 hora: 10:05.',
        sender: '2662',
      );

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 15500.0);
      expect(proposal.currencyId, 'VES');
      expect(proposal.type, TransactionType.income);
      expect(proposal.counterpartyName, '0412-0000001');
      expect(proposal.bankRef, '100000000005');
      expect(proposal.date, DateTime(2026, 3, 12, 10, 5));
      expect(proposal.confidence, greaterThanOrEqualTo(0.9));
      expect(proposal.channel, CaptureChannel.sms);
    });

    test('Fixture 2662-3: Bs.31.250,40 sin espacio, fecha SIN ":"', () async {
      final event = makeEvent(
        'Recibiste un PagomovilBDV por Bs.31.250,40 del 0424-0000003 Ref: 100000000006 en fecha 12-03-26 hora: 11:25.',
        sender: '2662',
      );

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 31250.40);
      expect(proposal.currencyId, 'VES');
      expect(proposal.type, TransactionType.income);
      expect(proposal.counterpartyName, '0424-0000003');
      expect(proposal.bankRef, '100000000006');
      expect(proposal.date, DateTime(2026, 3, 12, 11, 25));
      expect(proposal.confidence, greaterThanOrEqualTo(0.9));
      expect(proposal.channel, CaptureChannel.sms);
    });

    test('Fixture 2662-4: Bs.6.125,30 sin espacio, fecha SIN ":"', () async {
      final event = makeEvent(
        'Recibiste un PagomovilBDV por Bs.6.125,30 del 0424-0000004 Ref: 000000000007 en fecha 12-03-26 hora: 13:45.',
        sender: '2662',
      );

      final proposal = await profile.tryParse(event, accountId: 'acc-bdv');

      expect(proposal, isNotNull);
      expect(proposal!.amount, 6125.30);
      expect(proposal.currencyId, 'VES');
      expect(proposal.type, TransactionType.income);
      expect(proposal.counterpartyName, '0424-0000004');
      expect(proposal.bankRef, '000000000007');
      expect(proposal.date, DateTime(2026, 3, 12, 13, 45));
      expect(proposal.confidence, greaterThanOrEqualTo(0.9));
      expect(proposal.channel, CaptureChannel.sms);
    });
  });

  group('BdvSmsProfile — Negative tests (should return null)', () {
    test('OTP clave de pago (1)', () async {
      final event = makeEvent(
        'BDV: La clave de pago para procesar tu operacion es 11111111',
      );

      expect(await profile.tryParse(event, accountId: 'acc-bdv'), isNull);
    });

    test('OTP clave de pago (2)', () async {
      final event = makeEvent(
        'BDV: La clave de pago para procesar tu operacion es 12345678',
      );

      expect(await profile.tryParse(event, accountId: 'acc-bdv'), isNull);
    });

    test('Codigo de vinculacion', () async {
      final event = makeEvent(
        'Tu codigo para proceder con la vinculacion de App Prueba es 1234567 abc1d23e4fg',
      );

      expect(await profile.tryParse(event, accountId: 'acc-bdv'), isNull);
    });

    test('Random unrelated message', () async {
      final event = makeEvent('Mensaje random cualquiera');

      expect(await profile.tryParse(event, accountId: 'acc-bdv'), isNull);
    });
  });

  group('BdvSmsProfile — parseVenezuelanNumber', () {
    test('11.000,00 -> 11000.0', () {
      expect(BdvSmsProfile.parseVenezuelanNumber('11.000,00'), 11000.0);
    });

    test('210,00 -> 210.0', () {
      expect(BdvSmsProfile.parseVenezuelanNumber('210,00'), 210.0);
    });

    test('1.234.567,89 -> 1234567.89', () {
      expect(BdvSmsProfile.parseVenezuelanNumber('1.234.567,89'), 1234567.89);
    });
  });

  group('BdvSmsProfile — parseDate', () {
    test('10-03-26 08:15 -> DateTime(2026, 3, 10, 8, 15)', () {
      expect(
        BdvSmsProfile.parseDate('10-03-26', '08:15'),
        DateTime(2026, 3, 10, 8, 15),
      );
    });

    test('05-10-23 11:20 -> DateTime(2023, 10, 5, 11, 20)', () {
      expect(
        BdvSmsProfile.parseDate('05-10-23', '11:20'),
        DateTime(2023, 10, 5, 11, 20),
      );
    });
  });

  group('BdvSmsProfile — accountId passthrough', () {
    test('null accountId is preserved in proposal', () async {
      final event = makeEvent(
        'Recibiste un PagomovilBDV por Bs. 900,00 del 0412-0000001 Ref: 000000000003 en fecha: 14-01-25 hora: 16:40',
      );

      final proposal = await profile.tryParse(event, accountId: null);
      expect(proposal, isNotNull);
      expect(proposal!.accountId, isNull);
    });
  });
}
