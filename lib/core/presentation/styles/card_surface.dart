import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/theme.dart';

/// The background of the cards of the app: a thin border and no shadows. In
/// dark mode they are tinted with the accent color.
BoxDecoration cardSurfaceDecoration(BuildContext context) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;

  return BoxDecoration(
    color: isDark ? colors.primary.withValues(alpha: 0.08) : theme.cardColor,
    borderRadius: BorderRadius.circular(getCardBorderRadius()),
    border: Border.all(
      color: isDark
          ? colors.primary.withValues(alpha: 0.1)
          : colors.outlineVariant.withValues(alpha: 0.4),
    ),
  );
}
