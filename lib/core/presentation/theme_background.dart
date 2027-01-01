import 'package:flutter/material.dart';
import 'package:nitido/core/extensions/color.extensions.dart';

/// The background that the user chose, or null if it is not one.
Color? parseBackground(String? hex, {required bool isDark}) {
  if (hex == null || !RegExp(r'^#?[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
  return readableBackground(ColorHex.get(hex), isDark: isDark);
}

/// The closest color to [color] where the texts can be read: over a middle gray
/// neither the light nor the dark ones can.
Color readableBackground(Color color, {required bool isDark}) {
  var result = color;

  while (isDark
      ? result.computeLuminance() > 0.02
      : result.computeLuminance() < 0.8) {
    result = Color.lerp(result, isDark ? Colors.black : Colors.white, 0.05)!;
  }

  return result;
}

double contrastBetween(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

extension BackgroundColorScheme on ColorScheme {
  /// The same colors with the surfaces and the borders of a [background], and
  /// with an accent that can be read over them.
  ColorScheme withBackground(Color background) {
    final isDark = brightness == Brightness.dark;
    final ink = isDark ? Colors.white : Colors.black;
    Color tone(double amount) => Color.lerp(background, ink, amount)!;

    final highest = tone(0.08);
    var accent = primary;
    while (contrastBetween(accent, highest) < 4.5) {
      accent = Color.lerp(accent, ink, 0.05)!;
    }

    return copyWith(
      primary: accent,
      onPrimary: contrastBetween(onPrimary, accent) < 4.5
          ? accent.getContrastColor()
          : onPrimary,
      // In the light theme the page is the surface
      surface: isDark ? tone(0.04) : background,
      surfaceContainerLowest: isDark ? background : Colors.white,
      surfaceContainerLow: tone(0.03),
      surfaceContainer: tone(0.05),
      surfaceContainerHigh: tone(0.065),
      surfaceContainerHighest: highest,
      outlineVariant: tone(0.22),
    );
  }
}
