import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

class LabelValueInfoItem {
  final Widget value;
  final String label;

  const LabelValueInfoItem({required this.value, required this.label});
}

class LabelValueInfoTable extends StatelessWidget {
  const LabelValueInfoTable({super.key, required this.items});

  final List<LabelValueInfoItem> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Table(
        border: TableBorder(
          borderRadius: BorderRadius.circular(0),
          horizontalInside: BorderSide(
            color: Theme.of(
              context,
            ).colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        // The labels on one line, unless they are too long
        columnWidths: const {
          0: MinColumnWidth(IntrinsicColumnWidth(), FractionColumnWidth(0.45)),
          1: FlexColumnWidth(),
        },
        children: items
            .mapIndexed(
              (i, e) => TableRow(
                children: [
                  TableCell(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 12, 12, 12),
                      child: Text(
                        e.label,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  TableCell(
                    child: DefaultTextStyle(
                      style: Theme.of(context).textTheme.labelLarge!,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 4,
                        ),
                        child: e.value,
                      ),
                    ),
                  ),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}
