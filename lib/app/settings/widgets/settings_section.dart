import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';

/// A group of settings in a card like the ones of the home, with one row below
/// the other. Without a [title] it is only the card.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    this.title,
    this.headerAction,
    required this.children,
  });

  final String? title;

  /// Shown at the end of the header, usually a [CardHeaderAction].
  final Widget? headerAction;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = SettingsTileTheme(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    if (title case final title?) {
      return CardWithHeader(
        title: title,
        headerAction: headerAction,
        bodyPadding: const EdgeInsets.only(bottom: 6),
        body: rows,
      );
    }

    final decoration = cardSurfaceDecoration(context);

    return DecoratedBox(
      decoration: decoration,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: decoration.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: rows,
        ),
      ),
    );
  }
}

/// The look of the rows of the settings, like the rows of the cards of the
/// home.
class SettingsTileTheme extends StatelessWidget {
  const SettingsTileTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final secondary = theme.textTheme.bodyMedium!.copyWith(
      fontSize: 13,
      color: colors.onSurfaceVariant,
    );

    return ListTileTheme.merge(
      iconColor: colors.primary,
      horizontalTitleGap: 12,
      minLeadingWidth: 24,
      titleTextStyle: theme.textTheme.bodyLarge!.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
      subtitleTextStyle: secondary,
      leadingAndTrailingTextStyle: secondary,
      child: child,
    );
  }
}
