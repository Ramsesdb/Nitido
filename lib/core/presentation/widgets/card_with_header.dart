import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/styles/button_styles.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class CardWithHeader extends StatelessWidget {
  const CardWithHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.headerAction,
    required this.body,
    this.bodyPadding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.footer,
    this.titleBuilder,
  });

  final Widget body;
  final Widget? footer;

  final String title;
  final Widget Function(String title)? titleBuilder;
  final String? subtitle;

  /// Shown at the end of the header, usually a [CardHeaderAction].
  final Widget? headerAction;

  final EdgeInsets bodyPadding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final decoration = cardSurfaceDecoration(context);

    return DecoratedBox(
      decoration: decoration,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: decoration.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                headerAction == null ? 14 : 8,
                8,
                headerAction == null ? 8 : 2,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DefaultTextStyle(
                          style: textTheme.titleMedium!.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          child: titleBuilder != null
                              ? titleBuilder!(title)
                              : Text(title),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: textTheme.bodySmall!.copyWith(
                              color: AppColors.of(context).textHint,
                            ),
                          ),
                      ],
                    ),
                  ),
                  ?headerAction,
                ],
              ),
            ),
            Padding(padding: bodyPadding, child: body),
            ?footer,
          ],
        ),
      ),
    );
  }
}

/// The action of the header of a [CardWithHeader]: a text button with an icon.
class CardHeaderAction extends StatelessWidget {
  const CardHeaderAction({
    super.key,
    required this.text,
    this.icon = Icons.arrow_forward_rounded,
    required this.onTap,
  });

  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        visualDensity: VisualDensity.compact,
      ),
      iconAlignment: IconAlignment.end,
      icon: Icon(icon, size: 16),
      label: Text(text),
    );
  }
}

/// A card footer with a single button, used in the `CardWithHeader` widget.
/// By default, the button has a "see more" text and icon, but both can be customized.
class CardFooterWithSingleButton extends StatelessWidget {
  const CardFooterWithSingleButton({
    super.key,
    this.text,
    this.onButtonClick,
    this.icon,
  });

  final String? text;
  final Widget? icon;
  final VoidCallback? onButtonClick;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    const double indent = 16;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(
          height: 1,
          thickness: 1,
          indent: indent,
          endIndent: indent,
          color: Theme.of(
            context,
          ).colorScheme.outlineVariant.withValues(alpha: 0.35),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(buttonHeight),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(
              horizontal: indent,
              vertical: 8,
            ),
            shape: RoundedRectangleBorder(),
          ),
          onPressed: onButtonClick,
          icon:
              icon ??
              Transform.rotate(
                angle: -180 * 3.14 / 180,
                child: const Icon(Icons.menu_open),
              ),
          label: Text(text ?? t.ui_actions.see_more),
        ),
      ],
    );
  }
}
