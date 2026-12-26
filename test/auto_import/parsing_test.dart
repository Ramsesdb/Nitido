import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/services/auto_import/parsing.dart';

void main() {
  test('amounts in both formats', () {
    for (final (text, value) in <(String, double?)>[
      ('11.000,00', 11000),
      ('210,00', 210),
      ('1.234.567,89', 1234567.89),
      ('1,234,567.89', 1234567.89),
      ('1.234', 1234),
      ('1,5', 1.5),
      ('0.125', 0.125),
      ('0.01500000', 0.015),
      ('1234.5', 1234.5),
      ('1234.567', 1234.567),
      ('7', 7),
      ('06.04.2026', null),
      ('1.23,4,5', null),
      ('', null),
      ('abc', null),
    ]) {
      expect(parseAmount(text), value, reason: text);
    }
  });

  test('an amount has to be written in the text', () {
    const text = 'Compra por Bs. 1.234,56 el 06-04-26';
    expect(textHasAmount(text, 1234.56), isTrue);
    expect(textHasAmount(text, 123456), isFalse);
    expect(textHasAmount(text, 234.56), isFalse);
  });

  test('texts with codes or without money are never sent to the AI', () {
    for (final text in [
      'BDV\nLa clave de pago para tu operacion es 11111111',
      'Tu codigo de verificacion es 123456. Compra por Bs. 100,00',
      'Tu código es 123456 para pagar \$20',
      'OTP 123456 compra \$20',
      'Token 123456 Bs. 20',
      'OTP123456 para pagar Bs. 500,00',
      'Usa 123456 para autorizar tu compra por Bs. 500,00',
      'Usa 123456 en tu compra por Bs. 500,00. No lo compartas',
      '123456 para confirmar tu compra por Bs. 500,00',
      'Tu numero secreto es 123456 para el pago de Bs. 500,00',
      'Tu co\u0301digo es 123456 para pagar Bs. 500,00',
      'Tenemos una novedad para ti',
      'Nueva promoción en Bs.',
    ]) {
      expect(canBeSentToAi(text), isFalse, reason: text);
    }
    expect(canBeSentToAi('Compra por \$12,50 en la farmacia'), isTrue);
    expect(canBeSentToAi('Compra autorizada en Pinturas X, Bs. 5'), isTrue);
    expect(canBeSentToAi('Pago recibido por Bs. 100,00 Ref 1'), isTrue);
  });
}
