import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nitido/app/stats/widgets/finance_health/finance_health_main_info.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/services/finance_health_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The score of the financial health can be read on its card, whatever it is:
/// the lowest one and the pale yellows and greens of the higher ones too.
void main() {
  double contrast(Color fg, Color bg) {
    final a = fg.computeLuminance() + 0.05;
    final b = bg.computeLuminance() + 0.05;
    return a > b ? a / b : b / a;
  }

  // From nothing saved and nothing left without income to everything, and the
  // unknown one
  const scores = [
    FinanceHealthData(monthsWithoutIncome: 0, savingsPercentage: 0),
    FinanceHealthData(monthsWithoutIncome: 10, savingsPercentage: 0),
    FinanceHealthData(monthsWithoutIncome: 10, savingsPercentage: 10),
    FinanceHealthData(monthsWithoutIncome: 10, savingsPercentage: 100),
    FinanceHealthData(monthsWithoutIncome: null, savingsPercentage: null),
  ];

  for (final (dark, amoled) in [(false, false), (true, false), (true, true)]) {
    testWidgets('readable score, dark=$dark, amoled=$amoled', (tester) async {
      appStateSettings[SettingKey.font] = '0';
      GoogleFonts.config.allowRuntimeFetching = false;

      for (final data in scores) {
        late Color card;

        await tester.pumpWidget(
          TranslationProvider(
            child: Builder(
              builder: (context) => MaterialApp(
                theme: getThemeData(
                  context,
                  isDark: dark,
                  amoledMode: amoled,
                  lightDynamic: null,
                  darkDynamic: null,
                  accentColor: 'auto',
                ),
                home: Scaffold(
                  body: Builder(
                    builder: (context) {
                      card = Color.alphaBlend(
                        cardSurfaceDecoration(context).color!,
                        Theme.of(context).scaffoldBackgroundColor,
                      );
                      return FinanceHealthMainInfo(financeHealthData: data);
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 2));

        final score = tester.widget<RichText>(
          find.textContaining('/ 100', findRichText: true),
        );
        // The first piece of text is the score
        Color? colorOfFirst(InlineSpan span, TextStyle inherited) {
          final style = inherited.merge(span.style);
          if (span is! TextSpan) return null;
          if (span.text != null) return style.color;
          for (final child in span.children ?? const <InlineSpan>[]) {
            if (colorOfFirst(child, style) case final color?) return color;
          }
          return null;
        }

        final color = colorOfFirst(score.text, const TextStyle())!;
        expect(
          contrast(color, card),
          greaterThan(4.5),
          reason: '${data.healthyScore}: $color $card',
        );

        await tester.pumpWidget(const SizedBox());
      }
    });
  }
}
