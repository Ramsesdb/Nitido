import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/services/user-setting/private_mode_service.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';

import '../support/widgets.dart';

void main() {
  useAppDatabaseInWidgets();

  testWidgets('what is built with the private mode on is never readable', (
    tester,
  ) async {
    await tester.runAsync(
      () => PrivateModeService.instance.setPrivateMode(true),
    );
    addTearDown(() => PrivateModeService.instance.setPrivateMode(false));

    // Turned on by hand, not at launch: already in the first frame
    await tester.pumpWidget(
      wrapWithApp(const BlurBasedOnPrivateMode(child: Text('4.827,53'))),
    );

    final blur = tester.widget<ImageFiltered>(find.byType(ImageFiltered));
    expect(blur.enabled, isTrue);

    await unmount(tester);
  });

  testWidgets('the blur of the private mode grows with the text', (
    tester,
  ) async {
    await tester.runAsync(
      () => PrivateModeService.instance.setPrivateMode(true),
    );
    addTearDown(() => PrivateModeService.instance.setPrivateMode(false));

    // A big amount with the blur of a small one can still be read
    for (final (fontSize, textScale, sigma) in [
      (14.0, 1.0, 7.5),
      (36.0, 1.0, 36 * 0.38),
      (36.0, 2.0, 72 * 0.38),
    ]) {
      await tester.pumpWidget(
        wrapWithApp(
          CurrencyDisplayer(
            amountToConvert: 4827.53,
            integerStyle: TextStyle(fontSize: fontSize),
          ),
          textScale: textScale,
        ),
      );
      await settle(tester);

      final blur = tester.widget<ImageFiltered>(find.byType(ImageFiltered));
      expect(blur.enabled, isTrue);
      expect(blur.imageFilter, ImageFilter.blur(sigmaX: sigma, sigmaY: sigma));
    }

    await unmount(tester);
  });
}
