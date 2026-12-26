import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nitido/core/extensions/padding.extension.dart';
import 'package:nitido/core/presentation/responsive/app_breakpoints.dart';
import 'package:nitido/core/presentation/responsive/breakpoints.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class ReorderableListTileStyling extends StatelessWidget {
  const ReorderableListTileStyling({
    super.key,
    required this.child,
    this.card = false,
  });

  final ListTile child;

  /// Looks like the cards of the app instead of a filled tile.
  final bool card;

  Widget _buildCard(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final decoration = cardSurfaceDecoration(context);
    final radius = decoration.borderRadius! as BorderRadius;

    return DecoratedBox(
      // Opaque, so the dragged one does not show the ones below
      decoration: decoration.copyWith(
        color: Color.alphaBlend(
          decoration.color!,
          theme.scaffoldBackgroundColor,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: ListTileTheme.merge(
          titleTextStyle: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: colors.onSurface,
          ),
          subtitleTextStyle: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 13,
            color: colors.onSurfaceVariant,
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (card) return _buildCard(context);

    return Material(
      child: ListTileTheme(
        tileColor: Theme.of(context).colorScheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: child,
      ),
    );
  }
}

class ColumnWithReorderableListAndSearch extends StatefulWidget {
  const ColumnWithReorderableListAndSearch({
    super.key,
    required this.onSearchChanged,
    required this.child,
    required this.onAddPressed,
    required this.addText,
    this.debounceDuration = const Duration(milliseconds: 225),
  });

  final void Function(String) onSearchChanged;
  final VoidCallback onAddPressed;
  final String addText;
  final Widget child;
  final Duration debounceDuration;

  static EdgeInsets listPadding(BuildContext context) => EdgeInsets.fromLTRB(
    16,
    6,
    16,
    BreakPoint.of(context).isLargerThan(BreakpointID.sm) ? 16 : 74,
  );

  @override
  State<ColumnWithReorderableListAndSearch> createState() =>
      _ColumnWithReorderableListAndSearchState();
}

class _ColumnWithReorderableListAndSearchState
    extends State<ColumnWithReorderableListAndSearch> {
  Timer? _debounce;

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(widget.debounceDuration, () {
      widget.onSearchChanged(query);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    final showTopAddButton = BreakPoint.of(
      context,
    ).isLargerThan(BreakpointID.sm);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 16,
          ).withSafeBottom(context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 16,
            children: [
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: appBreakPoints
                        .firstWhere((bp) => bp.id == BreakpointID.md)
                        .width,
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: t.general.tap_to_search,
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                    onChanged: _onSearchChanged,
                  ),
                ),
              ),
              if (showTopAddButton)
                FilledButton.icon(
                  onPressed: widget.onAddPressed,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(widget.addText),
                ),
            ],
          ),
        ),
        Expanded(child: widget.child),
      ],
    );
  }
}
