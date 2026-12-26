import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/animated_progress_bar.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The percentage written inside a progress bar can be read on its fill.
void main() {
  double contrast(Color fg, Color bg) {
    final a = fg.computeLuminance() + 0.05;
    final b = bg.computeLuminance() + 0.05;
    return a > b ? a / b : b / a;
  }

  testWidgets('readable percentage on a full bar in dark', (tester) async {
    appStateSettings[SettingKey.font] = '0';
    GoogleFonts.config.allowRuntimeFetching = false;
    late List<Color> fills;

    await tester.pumpWidget(
      TranslationProvider(
        child: Builder(
          builder: (context) => MaterialApp(
            theme: getThemeData(
              context,
              isDark: true,
              amoledMode: false,
              lightDynamic: null,
              darkDynamic: null,
              accentColor: 'auto',
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  fills = [
                    Theme.of(context).colorScheme.primary,
                    AppColors.of(context).danger,
                    AppColors.of(context).success,
                  ];
                  return Column(
                    children: [
                      for (final color in fills)
                        AnimatedProgressBar(
                          key: ValueKey(color),
                          value: 1,
                          width: 16,
                          showPercentageText: true,
                          color: color,
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    for (final color in fills) {
      // The copy drawn over the fill is the one that is not read aloud
      final label = tester.widget<RichText>(
        find.descendant(
          of: find.descendant(
            of: find.byKey(ValueKey(color)),
            matching: find.byType(ExcludeSemantics),
          ),
          matching: find.byType(RichText),
        ),
      );
      Color? written;
      label.text.visitChildren((span) {
        written = span.style?.color;
        return written == null;
      });
      expect(contrast(written!, color), greaterThan(4.5), reason: '$color');
    }

    await tester.pumpWidget(const SizedBox());
  });
}
