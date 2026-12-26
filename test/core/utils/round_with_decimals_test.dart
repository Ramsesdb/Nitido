import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/extensions/numbers.extensions.dart';

void main() {
  test('rounding keeps big amounts, and there is no minus zero', () {
    expect(2.345.roundWithDecimals(2), 2.35);
    expect((-2.345).roundWithDecimals(2), -2.35);
    expect(98765432109.55.roundWithDecimals(8), closeTo(98765432109.55, 1e-4));
    expect(
      -98765432109.55.roundWithDecimals(8),
      closeTo(-98765432109.55, 1e-4),
    );

    // The dust of a sum that should be zero
    expect((-1e-12).roundWithDecimals(8).isNegative, isFalse);
  });
}
