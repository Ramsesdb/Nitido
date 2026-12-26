import 'package:flutter/material.dart';
import 'package:nitido/core/extensions/padding.extension.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/core/presentation/widgets/card_with_header.dart';

/// For pages made with [Card] widgets: they look like the cards of the app.
ThemeData settingsCardsTheme(BuildContext context) {
  final card = cardSurfaceDecoration(context);

  return Theme.of(context).copyWith(
    cardTheme: CardThemeData(
      color: card.color,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: card.borderRadius!,
        side: (card.border! as Border).top,
      ),
    ),
  );
}

/// The scrollable body of a page of settings, with its cards.
class SettingsPageBody extends StatelessWidget {
  const SettingsPageBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16).withSafeBottom(context),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: children,
    ),
  );
}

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
