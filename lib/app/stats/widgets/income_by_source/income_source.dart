import 'package:flutter/material.dart';
import 'package:nitido/app/stats/widgets/income_by_source/source_dimension_toggle.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/models/tags/tag.dart';
import 'package:nitido/core/models/transaction/transaction.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// A tag or a category, with the part of the income that comes from it.
class IncomeSource {
  /// Null for the income without tags
  final String? id;

  final String name;
  final Color color;

  /// Only when the income is divided by categories
  final Category? category;

  double value = 0;
  int numberOfTransactions = 0;

  IncomeSource({
    required this.id,
    required this.name,
    required this.color,
    this.category,
  });

  Widget icon(BuildContext context, {required double size}) => category != null
      ? IconDisplayer.fromCategory(context, category: category!, size: size)
      : Icon(Tag.icon, size: size, color: color);
}

/// Divides the income between its sources, the biggest first.
///
/// The value of a transaction with several tags is split between them, so the
/// sources always add up to the total income.
List<IncomeSource> groupIncomeBySource(
  List<MoneyTransaction> transactions,
  BreakdownDimension dimension,
) {
  final sources = <String?, IncomeSource>{};

  for (final transaction in transactions) {
    final sourcesOfTransaction = switch (dimension) {
      BreakdownDimension.category => [_categorySource(transaction.category!)],
      BreakdownDimension.tag when transaction.tags.isEmpty => [
        IncomeSource(id: null, name: t.tags.without_tags, color: Colors.grey),
      ],
      BreakdownDimension.tag => [
        for (final tag in transaction.tags)
          IncomeSource(id: tag.id, name: tag.name, color: tag.colorData),
      ],
    };

    final value =
        (transaction.currentValueInPreferredCurrency ?? 0) /
        sourcesOfTransaction.length;

    for (final source in sourcesOfTransaction) {
      sources.putIfAbsent(source.id, () => source)
        ..value += value
        ..numberOfTransactions += 1;
    }
  }

  return sources.values.toList()..sort((a, b) => b.value.compareTo(a.value));
}

IncomeSource _categorySource(Category category) {
  final mainCategory = category.parentCategory ?? category;

  return IncomeSource(
    id: mainCategory.id,
    name: mainCategory.name,
    color: ColorHex.get(mainCategory.color),
    category: mainCategory,
  );
}
