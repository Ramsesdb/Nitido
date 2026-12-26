import 'dart:math';

import 'package:flutter/material.dart';

import '../../utils/list_tile_action_item.dart';

/// Round buttons with their label below, like the quick uses of the home.
class NitidoQuickActionsButton extends StatelessWidget {
  const NitidoQuickActionsButton({super.key, required this.actions});

  final List<ListTileActionItem> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 4,
          runSpacing: 12,
          children: [for (final item in actions) _QuickAction(item: item)],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.item});

  final ListTileActionItem item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelSmall!.copyWith(
      fontWeight: FontWeight.w500,
      color: colors.onSurface.withValues(alpha: 0.85),
    );
    // Only the actions with a role have their own color
    final (background, foreground) = item.role == null
        ? (colors.primaryContainer, colors.onPrimaryContainer)
        : (
            item.getColorBasedOnRole(context).withValues(alpha: 0.15),
            item.getColorBasedOnRole(context),
          );

    // Wider if a word of the label needs it, so that no word is split
    final painter = TextPainter(
      text: TextSpan(text: item.label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = max(76.0, painter.minIntrinsicWidth.ceilToDouble() + 8);
    painter.dispose();

    return Semantics(
      button: true,
      enabled: item.onClick != null,
      child: Opacity(
        opacity: item.onClick == null ? 0.4 : 1,
        child: InkWell(
          onTap: item.onClick,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: width,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: background,
                    child: Icon(item.icon, size: 24, color: foreground),
                  ),
                  Text(
                    item.label,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: style,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
