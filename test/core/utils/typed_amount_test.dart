import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/utils/text_field_utils.dart';

void main() {
  test('reads the decimals after a comma or a dot, and the thousands', () {
    for (final (text, amount) in [
      ('1234', 1234.0),
      ('1234.56', 1234.56),
      ('1234,56', 1234.56),
      ('1.234,56', 1234.56),
      ('1,234.56', 1234.56),
      ('1.234.567', 1234567.0),
      ('5.000', 5000.0),
      ('0,5', 0.5),
      (',5', 0.5),
      ('12,', 12.0),
      (' 1 234,5 ', 1234.5),
    ]) {
      expect(parseTypedAmount(text), amount, reason: text);
    }
  });

  test('never cuts off what it cannot read', () {
    for (final text in ['', '1.2.3', '1,234,5', '1.2345', 'Bs 5', '.', '-5']) {
      expect(parseTypedAmount(text), isNull, reason: text);
    }
    // A currency without decimals
    expect(parseTypedAmount('1,5', decimalPlaces: 0), isNull);
    expect(parseTypedAmount('1.500', decimalPlaces: 0), 1500);
  });

  test('with three decimals or more a lone separator is not of thousands', () {
    expect(parseTypedAmount('517,962', decimalPlaces: 6), 517.962);
    expect(parseTypedAmount('36.5000', decimalPlaces: 6), 36.5);
    expect(parseTypedAmount('1.234,5', decimalPlaces: 6), 1234.5);
  });

  test('takes negative amounts only when asked to', () {
    expect(parseTypedAmount('-1.234,56', allowNegative: true), -1234.56);
    expect(parseTypedAmount('−10', allowNegative: true), -10);
  });

  test('the validator says why an amount is not accepted', () {
    expect(amountValidator('1.234,56'), isNull);
    expect(amountValidator(''), isNull);
    expect(amountValidator('', isRequired: true), isNotNull);
    expect(amountValidator('1,2345'), contains('2'));
    expect(amountValidator('1.2.3'), isNot(amountValidator('1,2345')));
  });
}
