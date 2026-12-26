import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/styles/card_surface.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class SettingsSearchBar extends StatelessWidget {
  const SettingsSearchBar({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final decoration = cardSurfaceDecoration(context);

    return SearchBar(
      leading: const Icon(Icons.search),
      hintText: t.more.search.hint,
      onChanged: onChanged,
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(decoration.color),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 16),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: decoration.borderRadius!),
      ),
      side: WidgetStatePropertyAll((decoration.border! as Border).top),
    );
  }
}
