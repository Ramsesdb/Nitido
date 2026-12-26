import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/presentation/animations/animated_floating_button.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// The floating button can be read in the dark themes, where the primary color
/// is a light one.
void main() {
  double contrast(Color fg, Color bg) {
    final a = fg.computeLuminance() + 0.05;
    final b = bg.computeLuminance() + 0.05;
    return a > b ? a / b : b / a;
  }

  for (final amoled in [false, true]) {
    testWidgets('readable floating button, amoled=$amoled', (tester) async {
      appStateSettings[SettingKey.font] = '0';
      GoogleFonts.config.allowRuntimeFetching = false;
      late ThemeData theme;

      await tester.pumpWidget(
        TranslationProvider(
          child: Builder(
            builder: (context) {
              theme = getThemeData(
                context,
                isDark: true,
                amoledMode: amoled,
                lightDynamic: null,
                darkDynamic: null,
                accentColor: 'auto',
              );
              return MaterialApp(
                theme: theme,
                home: const Scaffold(
                  floatingActionButton: AnimatedFloatingButton(
                    icon: Icon(Icons.add),
                    text: 'Create',
                    isExtended: true,
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      final label = tester.widget<RichText>(
        find.descendant(
          of: find.text('Create'),
          matching: find.byType(RichText),
        ),
      );
      final icon = IconTheme.of(tester.element(find.byIcon(Icons.add)));
      final gradient =
          (tester
                      .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                      .decoration
                  as BoxDecoration)
              .gradient!;

      // The glass lets the background through
      for (final glass in gradient.colors) {
        final behind = Color.alphaBlend(glass, theme.scaffoldBackgroundColor);
        for (final color in [label.text.style!.color!, icon.color!]) {
          expect(contrast(color, behind), greaterThan(4.5), reason: '$behind');
        }
      }

      await tester.pumpWidget(const SizedBox());
    });
  }
}
