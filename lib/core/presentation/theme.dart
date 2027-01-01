import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:nitido/core/database/services/user-setting/enum/app-fonts.enum.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/presentation/styles/borders.dart';
import 'package:nitido/core/presentation/styles/button_styles.dart';
import 'package:nitido/core/presentation/theme_background.dart';

import 'app_colors.dart';

bool isAppUsingDynamicColors = false;

bool isAppInDarkBrightness(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;
bool isAppInLightBrightness(BuildContext context) =>
    !isAppInDarkBrightness(context);

double getCardBorderRadius() {
  return 16.0;
}

extension TextThemeExtension on TextTheme {
  /// Returns a new [TextTheme] where selected body and label text styles have their
  /// color updated to the specified [color].
  ///
  /// The styles affected by this change are:
  /// - [bodyLarge]
  /// - [bodyMedium]
  /// - [bodySmall]
  /// - [labelMedium]
  /// - [labelSmall]
  TextTheme withDifferentBodyColors(Color color) {
    TextStyle? applyColor(TextStyle? style) => style?.copyWith(color: color);

    return copyWith(
      bodyLarge: applyColor(bodyLarge),
      bodyMedium: applyColor(bodyMedium),
      bodySmall: applyColor(bodySmall),
      labelMedium: applyColor(labelMedium),
      labelSmall: applyColor(labelSmall),
    );
  }
}

ThemeData getThemeData(
  BuildContext context, {
  required bool isDark,
  required bool amoledMode,
  required ColorScheme? lightDynamic,
  required ColorScheme? darkDynamic,
  required String accentColor,

  /// Instead of the background of always, in hexadecimal. [amoledMode] is before
  /// than the dark one.
  String? darkBackground,
  String? lightBackground,

  /// Instead of the one of the settings, which are not read then.
  String? fontFamily,
}) {
  ThemeData theme;

  ColorScheme lightColorScheme;
  ColorScheme darkColorScheme;

  if (lightDynamic != null && darkDynamic != null && accentColor == 'auto') {
    // On Android S+ devices, use the provided dynamic color scheme.
    // (Recommended) Harmonize the dynamic color scheme' built-in semantic colors.
    lightColorScheme = ColorScheme.fromSeed(
      seedColor: lightDynamic.primary,
      brightness: Brightness.light,
      surface: lightDynamic.primary.lightenPastel(amount: 0.91),
    ).harmonized();

    // Repeat for the dark color scheme.
    darkColorScheme = ColorScheme.fromSeed(
      seedColor: darkDynamic.primary,
      brightness: Brightness.dark,
      surface: amoledMode ? Colors.black : const Color(0xFF1A1A2E),
      surfaceContainerHighest: amoledMode
          ? const Color(0xFF0A0A0F)
          : const Color(0xFF222238),
    );

    // TODO: We can directly use the dynamic palette here, in the following way

    // lightColorScheme = lightDynamic.harmonized();
    // darkColorScheme = darkDynamic.harmonized();

    // if (amoledMode) {
    //   darkColorScheme = darkColorScheme.copyWith(surface: Colors.black);
    // }

    // However, the colorSchemes provided by the `dynamic_color` package do not generate the
    // new surface colors of Flutter 3.22. See https://github.com/material-foundation/flutter-packages/issues/582#issuecomment-2209591668
    // for more info

    isAppUsingDynamicColors = true; // ignore, only for demo purposes
  } else {
    // Otherwise, use fallback schemes:

    final accentColorValue = accentColor == 'auto'
        ? brandBlue
        : ColorHex.get(accentColor);

    /// Fallback scheme for light mode:
    lightColorScheme = ColorScheme.fromSeed(
      seedColor: accentColorValue,
      brightness: Brightness.light,
      surface: accentColorValue.lightenPastel(amount: 0.91),
    );

    /// Fallback scheme for dark mode (premium minimalist palette):
    darkColorScheme = ColorScheme.fromSeed(
      seedColor: accentColorValue,
      brightness: Brightness.dark,
      surface: amoledMode ? Colors.black : const Color(0xFF1A1A2E),
      surfaceContainerHighest: amoledMode
          ? const Color(0xFF0A0A0F)
          : const Color(0xFF222238),
    );
  }

  final background = isDark && amoledMode
      ? null
      : parseBackground(
          isDark ? darkBackground : lightBackground,
          isDark: isDark,
        );
  var colorScheme = isDark ? darkColorScheme : lightColorScheme;
  if (background != null) colorScheme = colorScheme.withBackground(background);

  AppColors customAppColors = AppColors.fromColorScheme(colorScheme);

  final font =
      fontFamily ??
      AppFonts.fromDB(appStateSettings[SettingKey.font])?.fontFamilyName;

  theme = ThemeData(
    colorScheme: colorScheme,
    brightness: isDark ? Brightness.dark : Brightness.light,
    useMaterial3: true,
    fontFamily: font,
    //materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    extensions: [customAppColors],
  );

  final textTheme = theme.textTheme.withDifferentBodyColors(
    customAppColors.textBody,
  );

  final cardColor = background != null
      ? (isDark
            ? colorScheme.surface
            : Color.lerp(background, Colors.white, 0.5)!)
      : isDark
      ? (amoledMode ? const Color(0xFF0A0A0F) : const Color(0xFF1A1A2E))
      : theme.colorScheme.primary.lightenPastel(amount: .96);

  final buttons = buttonThemes(isDark: isDark);

  return theme.copyWith(
    textTheme: textTheme,
    filledButtonTheme: buttons.filled,
    elevatedButtonTheme: buttons.elevated,
    outlinedButtonTheme: buttons.outlined,
    textButtonTheme: buttons.text,
    scaffoldBackgroundColor:
        background ??
        (isDark
            ? (amoledMode ? Colors.black : const Color(0xFF121220))
            : theme.colorScheme.surface),
    dividerTheme: const DividerThemeData(space: 0),
    cardColor: cardColor,
    cardTheme: CardThemeData(
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(getCardBorderRadius()),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: theme.colorScheme.surfaceContainerHighest,
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      floatingLabelBehavior: FloatingLabelBehavior.auto,
      hintStyle: TextStyle(color: customAppColors.textHint),
      border: UnderlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.only(
          topLeft: inputBorderRadius,
          topRight: inputBorderRadius,
          bottomLeft: inputBorderRadius,
          bottomRight: inputBorderRadius,
        ),
        //    borderSide: BorderSide(color: theme.colorScheme.outline),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: theme.colorScheme.primary,
      foregroundColor: theme.colorScheme.onPrimary,
    ),
    bottomSheetTheme: theme.bottomSheetTheme.copyWith(
      elevation: 0,
      dragHandleSize: const Size(25, 4),
      modalBackgroundColor: customAppColors.modalBackground,
      dragHandleColor: theme.colorScheme.onSurfaceVariant.withValues(
        alpha: 0.4,
      ),
      clipBehavior: Clip.hardEdge,
    ),
    listTileTheme: ListTileThemeData(minVerticalPadding: 12),
  );
}
