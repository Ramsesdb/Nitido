import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';

void main() {
  group('the rates of the cloud', () {
    double? read(
      String currency,
      double rate, {
      String? base,
      String? preferredCurrency = 'USD',
    }) => repairExchangeRate({
      'id': 'id',
      'date': '2026-06-01T09:00:00.000',
      'currencyCode': currency,
      'exchangeRate': rate,
      'source': 'bcv',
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

      // In bolivars, or without any meaning
      expect(read('EUR', 600), isNull);
      expect(read('USD', 500), isNull);
      expect(read('VES', 0), isNull);
    });

    test('of the previous versions are ignored when it is other one', () {
      expect(read('EUR', 600, preferredCurrency: 'VES'), isNull);
      expect(read('USD', 500, preferredCurrency: 'VES'), isNull);
      expect(read('GBP', 1.2, preferredCurrency: 'EUR'), isNull);
    });
  });

  group('the transactions of the cloud', () {
    ({double value, double? rate}) read(
      String type, {
      required double value,
      double? valueInDestiny,
      double? rate,
      String accountCurrency = 'USD',
      String preferredCurrency = 'USD',
    }) {
      final transaction = repairTransaction(
        {
          'id': 'id',
          'date': '2026-06-01T09:00:00.000',
          'accountID': 'account',
          'type': type,
          'value': value,
          'valueInDestiny': valueInDestiny,
          'exchangeRateApplied': rate,
        },
        accountCurrency: accountCurrency,
        preferredCurrency: preferredCurrency,
      );

      return (
        value: transaction['value'],
        rate: transaction['exchangeRateApplied'],
      );
    }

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
  });
}
