import 'package:flutter/material.dart';
import 'package:nitido/app/transactions/label_value_info_table.dart';

class LabelValueInfoListItem extends LabelValueInfoItem {
  final Widget? trailing;

  LabelValueInfoListItem({
    required super.value,
    required super.label,
    this.trailing,
  });
}

class LabelValueInfoList extends StatelessWidget {
  const LabelValueInfoList({super.key, required this.items});

  final List<LabelValueInfoListItem> items;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: items.length,
      separatorBuilder: (context, index) {
        return Divider(
          thickness: 1,
          indent: 16,
          endIndent: 16,
          color: colors.outlineVariant.withValues(alpha: 0.35),
        );
      },
      itemBuilder: (context, index) {
        final element = items[index];
        // The label is small, and the value stands out
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          titleTextStyle: textTheme.labelMedium!.copyWith(
            color: colors.onSurfaceVariant,
          ),
          subtitleTextStyle: textTheme.bodyLarge!.copyWith(
            color: colors.onSurface,
          ),
          title: Text(element.label),
          subtitle: element.value,
          trailing: element.trailing,
        );
      },
    );
  }
}
