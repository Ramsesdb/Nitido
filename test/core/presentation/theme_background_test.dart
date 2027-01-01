import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/theme_background.dart';

void main() {
  Future<ThemeData> theme(
    WidgetTester tester, {
    required bool isDark,
    bool amoledMode = false,
    String accentColor = 'auto',
    String? background,
  }) async {
    late ThemeData theme;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          theme = getThemeData(
            context,
            isDark: isDark,
            amoledMode: amoledMode,
            lightDynamic: null,
            darkDynamic: null,
            accentColor: accentColor,
            darkBackground: isDark ? background : null,
            lightBackground: isDark ? null : background,
            fontFamily: 'Nunito',
          );
          return const SizedBox();
        },
      ),
    );
    return theme;
  }

  testWidgets('without a chosen background the colors are the usual ones', (
    tester,
  ) async {
    final dark = await theme(tester, isDark: true);
    final black = await theme(tester, isDark: true, amoledMode: true);
    // What is not a color is ignored
    final broken = await theme(tester, isDark: true, background: 'blue');

    expect(dark.scaffoldBackgroundColor, const Color(0xFF121220));
    expect(dark.cardColor, const Color(0xFF1A1A2E));
    expect(black.scaffoldBackgroundColor, Colors.black);
    expect(broken.scaffoldBackgroundColor, const Color(0xFF121220));
  });

  testWidgets('pure black is before than a chosen background', (tester) async {
    final black = await theme(
      tester,
      isDark: true,
      amoledMode: true,
      background: '0D1B2A',
    );

    expect(black.scaffoldBackgroundColor, Colors.black);
  });

  testWidgets('everything can be read over any background and accent', (
    tester,
  ) async {
    for (final isDark in [true, false]) {
      for (final background in ['121212', 'FFFFFF', '808080', 'FF0000']) {
        for (final accent in ['1E1B2E', 'FFEB3B', '808080', 'B71C1C']) {
          final data = await theme(
            tester,
            isDark: isDark,
            background: background,
            accentColor: accent,
          );
          final colors = data.colorScheme;
          final reason = 'dark: $isDark, $background with $accent';

          for (final surface in [
            data.scaffoldBackgroundColor,
            data.cardColor,
            colors.surfaceContainer,
            colors.surfaceContainerHighest,
          ]) {
            for (final text in [
              colors.onSurface,
              colors.onSurfaceVariant,
              colors.primary,
            ]) {
              expect(
                contrastBetween(text, surface),
                greaterThanOrEqualTo(4.5),
                reason: reason,
              );
            }
          }
          expect(
            contrastBetween(colors.onPrimary, colors.primary),
            greaterThanOrEqualTo(4.5),
            reason: reason,
          );
        }
      }
    }
  });
}
