import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';

/// A shortcut to a page. Vertical ones go inside a card, as an icon with its
/// name below; horizontal ones are a card on their own.
class SettingCardItem extends StatelessWidget {
  const SettingCardItem({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.onTap,
    this.mainAxis = Axis.vertical,
    this.isPrimary = false,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Function() onTap;
  final Axis mainAxis;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isVertical = mainAxis == Axis.vertical;
    final card = cardSurfaceDecoration(context);
    final radius = isVertical
        ? BorderRadius.circular(12)
        : card.borderRadius! as BorderRadius;

    final texts = Column(
      crossAxisAlignment: isVertical
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isVertical ? 13 : 15,
            fontWeight: FontWeight.w600,
          ),
          textAlign: isVertical ? TextAlign.center : TextAlign.start,
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
            textAlign: isVertical ? TextAlign.center : TextAlign.start,
          ),
      ],
    );

    final content = Material(
      type: MaterialType.transparency,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onTap(),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: 10,
            horizontal: isVertical ? 4 : 16,
          ),
          child: Flex(
            direction: mainAxis,
            mainAxisSize: MainAxisSize.min,
            spacing: isVertical ? 8 : 12,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colors.primary, size: 22),
              ),
              isVertical ? texts : Expanded(child: texts),
            ],
          ),
        ),
      ),
    );

    if (isVertical) return content;

    return DecoratedBox(
      decoration: isPrimary
          ? card.copyWith(color: colors.primary.withValues(alpha: 0.12))
          : card,
      child: content,
    );
  }
}
