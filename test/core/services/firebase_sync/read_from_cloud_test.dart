import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';

void main() {
  group('the rates of the cloud', () {
    double? read(
      String currency,
      double rate, {
      String? base,
      String? preferredCurrency = 'USD',
      String source = 'bcv',
    }) => repairExchangeRate({
      'id': 'id',
      'date': '2026-06-01T09:00:00.000',
      'currencyCode': currency,
      'exchangeRate': rate,
      'source': source,
      'base': ?base,
    }, preferredCurrency: preferredCurrency)?['exchangeRate'];

    test('do not depend on the preferred currency', () {
      for (final preferredCurrency in ['USD', 'VES', 'EUR', null]) {
        expect(
          read('VES', 0.002, base: 'USD', preferredCurrency: preferredCurrency),
          0.002,
        );
      }
    });

    test('of the previous versions are repaired when it is the dollar', () {
      expect(read('VES', 0.002), 0.002);
      expect(read('VES', 500), 0.002);
      expect(read('EUR', 1.2), 1.2);
      expect(read('VES', 0.002, preferredCurrency: null), 0.002);

      // In bolivars: it waits for the rate of the bolivar
      expect(
        repairExchangeRate({
          'currencyCode': 'EUR',
          'exchangeRate': 600.0,
        }, preferredCurrency: 'USD')?['exchangeRateCurrency'],
        'VES',
      );
      // Without any meaning
      expect(read('USD', 500), isNull);
      expect(read('VES', 0), isNull);
    });

    test('of the previous versions are converted when it is the bolivar', () {
      final dollar = repairExchangeRate({
        'currencyCode': 'USD',
        'exchangeRate': 500.0,
        'source': 'bcv',
      }, preferredCurrency: 'VES')!;
      expect(dollar['currencyCode'], 'VES');
      expect(dollar['exchangeRate'], 0.002);
      expect(dollar['exchangeRateCurrency'], isNull);

      // Still in bolivars: it waits for the rate of the bolivar
      final euro = repairExchangeRate({
        'currencyCode': 'EUR',
        'exchangeRate': 600.0,
        'source': 'bcv',
      }, preferredCurrency: 'VES')!;
      expect(euro['exchangeRate'], 600);
      expect(euro['exchangeRateCurrency'], 'VES');

      // From when the dollar was the preferred one
      expect(read('VES', 0.002, preferredCurrency: 'VES'), 0.002);
      expect(read('EUR', 1.1, preferredCurrency: 'VES'), 1.1);
      expect(
        read('GBP', 1.2, preferredCurrency: 'VES', source: 'auto_frankfurter'),
        1.2,
      );
      // It could be in bolivars or in dollars
      expect(
        read('GBP', 635, preferredCurrency: 'VES', source: 'manual'),
        isNull,
      );
    });

    test('of the previous versions are ignored when it is other one', () {
      expect(read('GBP', 1.2, preferredCurrency: 'EUR'), isNull);
    });
  });

  group('the transactions of the cloud', () {
    Map<String, dynamic> repair(
      String type, {
      required double value,
      double? valueInDestiny,
      double? rate,
      String? source,
      String accountCurrency = 'USD',
      String? receivingCurrency,
      String preferredCurrency = 'USD',
    }) => repairTransaction(
      {
        'id': 'id',
        'date': '2026-06-01T09:00:00.000',
        'accountID': 'account',
        'type': type,
        'value': value,
        'valueInDestiny': valueInDestiny,
        'exchangeRateApplied': rate,
        'exchangeRateSource': source,
      },
      accountCurrency: accountCurrency,
      receivingCurrency: receivingCurrency,
      preferredCurrency: preferredCurrency,
    );

    ({double value, double? rate}) read(
      String type, {
      required double value,
      double? valueInDestiny,
      double? rate,
      String accountCurrency = 'USD',
      String preferredCurrency = 'USD',
    }) {
      final transaction = repair(
        type,
        value: value,
        valueInDestiny: valueInDestiny,
        rate: rate,
        accountCurrency: accountCurrency,
        preferredCurrency: preferredCurrency,
      );

      return (
        value: transaction['value'],
        rate: transaction['exchangeRateApplied'],
      );
    }

    test('say in which currency is the rate, when it is known', () {
      Object? currency(
        String accountCurrency,
        double rate, {
        String preferred = 'USD',
        String? source = 'bcv',
      }) => repair(
        'expense',
        value: -10,
        rate: rate,
        source: source,
        accountCurrency: accountCurrency,
        preferredCurrency: preferred,
      )['exchangeRateCurrency'];

      expect(currency('VES', 0.002), 'USD');
      expect(currency('VES', 0.002, preferred: 'EUR'), 'EUR');
      expect(currency('USD', 0.002, preferred: 'VES'), 'VES');
      expect(currency('EUR', 0.002), isNull);
      expect(currency('EUR', 1.25, source: 'manual'), isNull);
    });

    test('are turned around when they are a price of the bolivar', () {
      expect(
        read('expense', value: -10, rate: 0.002, preferredCurrency: 'VES'),
        (value: -10, rate: 500),
      );
    });

    test('keep the rate that they have', () {
      expect(read('expense', value: -10, rate: 1.2, accountCurrency: 'EUR'), (
        value: -10,
        rate: 1.2,
      ));
      expect(read('income', value: 10, rate: 500, preferredCurrency: 'VES'), (
        value: 10,
        rate: 500,
      ));
    });

    test('are repaired if an old version uploaded them wrong', () {
      expect(read('expense', value: -500, rate: 500, accountCurrency: 'VES'), (
        value: -500,
        rate: 0.002,
      ));
      expect(read('transfer', value: 100, valueInDestiny: 50000, rate: 0.002), (
        value: 100,
        rate: 500,
      ));
      // Created by the assistant
      expect(read('transfer', value: -10), (value: 10, rate: null));
    });

    test('repair the transfers as the migration v30 does', () {
      // The amount received was not saved: the app took the one sent
      final converted = repair(
        'transfer',
        value: -5,
        accountCurrency: 'VES',
        receivingCurrency: 'USD',
      );
      expect(converted['value'], 5);
      expect(converted['valueInDestiny'], 5);
      expect(converted['exchangeRateApplied'], 1);

      // Nothing to convert
      final same = repair(
        'transfer',
        value: 5,
        rate: 500,
        source: 'bcv',
        receivingCurrency: 'USD',
      );
      expect(same['valueInDestiny'], isNull);
      expect(same['exchangeRateApplied'], isNull);
      expect(same['exchangeRateSource'], isNull);
    });
  });
}
