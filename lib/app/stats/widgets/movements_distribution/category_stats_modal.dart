import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:nitido/app/stats/widgets/movements_distribution/tr_distribution_chart_item.dart';
import 'package:nitido/app/stats/widgets/label_value_row.dart';
import 'package:nitido/app/transactions/transactions.page.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/models/supported-icon/supported_icon.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/presentation/widgets/animated_progress_bar.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/currency_displayer.dart';
import 'package:nitido/core/presentation/widgets/number_ui_formatters/headline_amount.dart';
import 'package:nitido/core/presentation/widgets/transaction_filter/transaction_filter_set.dart';
import 'package:nitido/core/routes/route_utils.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

class SubcategoryModalItem {
  String id;
  String name;
  SupportedIcon icon;
  double value;

  SubcategoryModalItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.value,
  });
}

class CategoryStatsModal extends StatelessWidget {
  const CategoryStatsModal({
    super.key,
    required this.categoryData,
    required this.filters,
    required this.dateRangeText,
  });

  final TrDistributionChartItem<Category> categoryData;
  final TransactionFilterSet filters;

  final String dateRangeText;

  Future<List<SubcategoryModalItem>> getSubcategoriesData(
    BuildContext context,
  ) async {
    final t = Translations.of(context);

    List<SubcategoryModalItem> subcategories = [];

    for (final transaction in categoryData.transactions) {
      final notBelongToAnySubcatName = t.categories.select.without_subcategory;

      final categoryToEdit = subcategories.firstWhereOrNull(
        (x) => x.id == transaction.category!.id,
      );

      final trValue =
          (transaction.currentValueInPreferredCurrency ?? 0.0) *
          (transaction.type == TransactionType.expense ? -1 : 1);

      if (categoryToEdit != null) {
        categoryToEdit.value += trValue;
      } else {
        subcategories.add(
          SubcategoryModalItem(
            id: transaction.category!.id,
            name: transaction.category!.isMainCategory
                ? notBelongToAnySubcatName
                : transaction.category!.name,
            icon: transaction.category!.icon,
            value: trValue,
          ),
        );
      }
    }

    return subcategories.sorted((a, b) => b.value.compareTo(a.value));
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final theme = Theme.of(context);
    final greyText = theme.textTheme.bodyMedium!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              IconDisplayer.fromCategory(
                context,
                category: categoryData.category,
                size: 34,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      categoryData.category.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${categoryData.transactions.length} ${t.transaction.display(n: categoryData.transactions.length)}'
                          .toLowerCase(),
                      style: greyText,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => RouteUtils.pushRoute(
                  TransactionsPage(
                    filters: filters.copyWith(
                      categoriesIds: [categoryData.category.id],
                      includeParentCategoriesInSearch: true,
                    ),
                  ),
                ),
                icon: const Icon(Icons.open_in_new),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LabelValueRow(
            alignBottom: true,
            label: Text(dateRangeText, style: greyText),
            value: HeadlineAmount(amount: categoryData.value, size: 24),
          ),
        ],
      ),
    );

    // The header only scrolls when it does not fit. Dragging it down then
    // closes the sheet, which the list cannot do when it scrolls
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.6),
            child: SingleChildScrollView(primary: false, child: header),
          ),
          const Divider(),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              child: FutureBuilder(
                future: getSubcategoriesData(context),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const LinearProgressIndicator();
                  }

                  final subcategories = snapshot.data!;

                  // Filter subcategories with negative values to correctly
                  // display the bars:
                  final totalSum = subcategories
                      .where((e) => e.value > 0)
                      .map((e) => e.value)
                      .sum;

                  return Column(
                    children: List.generate(subcategories.length, (index) {
                      final subcategoryData = subcategories[index];

                      return ListTile(
                        leading: IconDisplayer.fromCategory(
                          context,
                          category: Category.fromDB(
                            categoryData.category.copyWith(
                              iconId: subcategoryData.icon.id,
                            ),
                            categoryData.category,
                          ),
                        ),
                        title: LabelValueRow(
                          label: Text(subcategoryData.name),
                          value: CurrencyDisplayer(
                            amountToConvert: subcategoryData.value,
                            integerStyle: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: AnimatedProgressBar(
                            value: max(subcategoryData.value / totalSum, 0),
                            radius: 99,
                            width: 6,
                            color: ColorHex.get(categoryData.category.color),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
