import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/calculator/widgets/share_card.dart';

import 'calculator_support.dart';

/// A phone of 360 dp, with the font of the app.
void main() {
  useCalculatorEnvironment();
  setUpAll(loadRates);
  setUpAll(() async {
    final loader = FontLoader('Nunito');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        File(
          'assets/fonts/Nunito/Nunito-$weight.ttf',
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await loader.load();
  });

  testWidgets('large amounts fit before the copy button', (tester) async {
    await openCalculator(tester);
    tester.view.physicalSize = const Size(1080, 2700);
    await settle(tester, 2);

    for (final amount in ['1', '100', '1234', '123456', '9' * 14]) {
      await press(tester, 'C$amount');
      await settle(tester, 6);
      expect(tester.takeException(), isNull, reason: amount);

      final box = find.byType(FittedBox);
      final copy = tester.getRect(find.byIcon(Icons.content_copy_outlined));
      for (final amountBox in [
        for (final element in box.evaluate())
          if (element.findAncestorWidgetOfExactType<ShareCard>() == null)
            element.renderObject! as RenderBox,
      ]) {
        final right = amountBox
            .localToGlobal(Offset(amountBox.size.width, 0))
            .dx;
        // The top one does not have a button next to it
        final isBottom =
            amountBox.localToGlobal(Offset.zero).dy > copy.top - 40;
        expect(right, lessThanOrEqualTo(isBottom ? copy.left : 360));
      }
    }

    // It does not accept more digits than it can convert exactly
    expect(topPane(tester), 'USD=999.999.999.999,00');
    expect(bottomPane(tester), 'VES=499.999.999.999.500,00');
    expect(find.text('499.999.999.999.500,00'), findsWidgets);
    await closeCalculator(tester);
  });
}
