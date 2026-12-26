import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nitido/app/auth/welcome_screen.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The name and the slogan can be read with both themes.
void main() {
  double contrast(Color fg, Color bg) {
    final a = Color.alphaBlend(fg, bg).computeLuminance() + 0.05;
    final b = bg.computeLuminance() + 0.05;
    return a > b ? a / b : b / a;
  }

  for (final dark in [false, true]) {
    testWidgets('readable welcome screen, dark=$dark', (tester) async {
      appStateSettings[SettingKey.font] = '0';
      GoogleFonts.config.allowRuntimeFetching = false;
      final previous = FlutterError.onError;
      late ThemeData theme;
      await tester.pumpWidget(
        TranslationProvider(
          child: Builder(
            builder: (context) {
              theme = getThemeData(
                context,
                isDark: dark,
                amoledMode: false,
                lightDynamic: null,
                darkDynamic: null,
                accentColor: 'auto',
              );
              return MaterialApp(theme: theme, home: const WelcomeScreen());
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      FlutterError.onError = previous;

      final bg = theme.scaffoldBackgroundColor;
      for (final text in ['TIDO', 'Tus cuentas, por fin claras.']) {
        final color = tester.widget<Text>(find.text(text)).style!.color!;
        expect(
          contrast(color, bg),
          greaterThan(3),
          reason: '"$text" $color on $bg',
        );
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
