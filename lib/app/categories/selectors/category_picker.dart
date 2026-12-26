import 'dart:math';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nitido/app/categories/selectors/category_button_selector.dart';
import 'package:nitido/app/categories/selectors/draggableScrollableKeyboardAware.mixin.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/utils/drift_utils.dart';
import 'package:nitido/core/extensions/color.extensions.dart';
import 'package:nitido/core/extensions/string.extension.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/supported-icon/icon_displayer.dart';
import 'package:nitido/core/presentation/animations/animated_expanded.dart';
import 'package:nitido/core/presentation/app_colors.dart';
import 'package:nitido/core/presentation/theme.dart';
import 'package:nitido/core/presentation/widgets/bottom_sheet_footer.dart';
import 'package:nitido/core/presentation/widgets/modal_container.dart';
import 'package:nitido/core/presentation/widgets/scrollable_with_bottom_gradient.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

Future<Category?> showCategoryPickerModal(
  BuildContext context, {
  required CategoryPicker modal,
  bool useRootNavigator = false,
}) {
  return showModalBottomSheet<Category>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useRootNavigator: useRootNavigator,
    builder: (context) {
      return modal;
    },
  );
}

class CategoryPicker extends StatefulWidget {
  CategoryPicker({
    super.key,
    required this.selectedCategory,
    required this.categoryType,
    this.showSubcategories = true,
    this.excludeCategoriesWithId = const [],
  }) : assert(categoryType.isNotEmpty);

  final Category? selectedCategory;
  final List<CategoryType> categoryType;

  /// IDs of categories to exclude from the list
  final List<String> excludeCategoriesWithId;

  final bool showSubcategories;

  @override
  State<CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<CategoryPicker>
    with DraggableScrollableKeyboardAware {
  Category? selectedCategory;

  final searchContoller = TextEditingController();

  @override
  void initState() {
    super.initState();

    selectedCategory = widget.selectedCategory;
  }

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);

    return buildDraggableSheet(
      minChildSize: 0.64,
      defaultSize: 0.65,
      builder: (context, scrollController) {
        return ModalContainer(
          title: t.categories.select.select_one,
          //subtitle: "Categoría seleccionada: Compras",
          titleBuilder: (title) {
            return Row(
              children: [
                Flexible(child: Text(title)),
                // if (selectedCategory != null) ...[
                //   const SizedBox(width: 8),
                //   IconDisplayer.fromCategory(context,
                //       category: selectedCategory!)
                // ]
              ],
            );
          },
          // endWidget:
          //     IconButton(onPressed: () {}, icon: Icon(Icons.more_vert)),
          body: StreamBuilder(
            stream: CategoryService.instance.getCategories(
              predicate: (c, p) => buildDriftExpr([
                c.parentCategoryID.isNull(),
                c.type.isInValues(widget.categoryType),
                c.id.isNotIn(widget.excludeCategoriesWithId),
                drift.Expression.or([
                  c.name.contains(searchContoller.text),
                  if (selectedCategory != null)
                    c.id.isValue(
                      selectedCategory?.parentCategoryID ??
                          selectedCategory!.id,
                    ),
                ]),
              ]),
            ),
            builder: (context, snapshot) {
              return Column(
                children: [
                  TextFormField(
                    controller: searchContoller,
                    decoration: InputDecoration(
                      filled: false,
                      isDense: false,
                      hintText: t.ui_actions.search,
                      labelText: t.general.tap_to_search,
                      floatingLabelStyle: const TextStyle(height: -0.0005),
                      prefixIcon: const Icon(Icons.search),
                      border: const UnderlineInputBorder(),
                    ),
                    onChanged: (value) {
                      rebuild();
                    },
                  ),
                  //  buildSelectAllButton(snapshot),
                  Expanded(
                    child: ScrollableWithBottomGradient(
                      gradientColor: AppColors.of(context).modalBackground,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      controller: scrollController,
                      child: buildCategoryList(snapshot, scrollController),
                    ),
                  ),
                ],
              );
            },
          ),
          footer: Column(
            children: [
              // ---- SUBCATEGORY SELECTOR ----
              if (selectedCategory != null && widget.showSubcategories)
                StreamBuilder(
                  stream: CategoryService.instance.getCategories(
                    predicate: (catTable, parentCatTable) =>
                        catTable.parentCategoryID.isValue(
                          selectedCategory!.parentCategoryID ??
                              selectedCategory!.id,
                        ) &
                        catTable.id.isNotIn(widget.excludeCategoriesWithId),
                  ),
                  builder: (context, snapshot) {
                    final subcategories = snapshot.data;

                    return AnimatedExpanded(
                      axis: Axis.vertical,
                      expand: snapshot.hasData && snapshot.data!.isNotEmpty,
                      duration: const Duration(milliseconds: 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 8),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Text(
                                  '${t.categories.subcategories}:',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium!
                                      .copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 4),
                              buildSubcategoryRow(context, subcategories),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    );
                  },
                ),

              //  -- End subcategory selector --
              BottomSheetFooter(
                onSaved: selectedCategory == null
                    ? null
                    : () {
                        // Use Navigator.of(context).pop instead of
                        // RouteUtils.popRoute: the picker may be mounted on
                        // the root navigator (when opened with
                        // useRootNavigator: true, e.g. from the voice review
                        // sheet). RouteUtils.popRoute always targets the
                        // inner navigatorKey, so it would silently fail to
                        // close the picker in that case. Navigator.of(context)
                        // resolves to whichever navigator actually hosts this
                        // modal — correct in both root and inner cases.
                        Navigator.of(context).pop(selectedCategory);
                      },
              ),
            ],
          ),
        );
      },
    );
  }

  SingleChildScrollView buildSubcategoryRow(
    BuildContext context,
    List<Category>? subcategories,
  ) {
    final isDarkMode = isAppInDarkBrightness(context);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (final subcat in subcategories ?? []) ...[
            ChoiceChip.elevated(
              selected: selectedCategory?.id == subcat.id,
              shape: RoundedRectangleBorder(
                side: BorderSide(
                  color: selectedCategory?.id == subcat.id
                      ? ColorHex.get(selectedCategory!.color)
                      : ColorHex.get(selectedCategory!.color).lighten(),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              label: Text(
                subcat.name,
                style: TextStyle(
                  color: selectedCategory?.id == subcat.id
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
              showCheckmark: false,
              selectedColor: selectedCategory != null
                  ? ColorHex.get(selectedCategory!.color)
                  : null,
              avatar: IconDisplayer(
                supportedIcon: subcat.icon,
                mainColor: selectedCategory?.id == subcat.id
                    ? Colors.white
                    : ColorHex.get(subcat.color).lighten(
                        isDarkMode ? IconDisplayer.darkLightenFactor : 0,
                      ),
                secondaryColor: Colors.transparent,
                padding: 0,
              ),
              onSelected: (selected) {
                if (selected) {
                  selectedCategory = subcat;
                } else {
                  selectedCategory = subcat.parentCategory;
                }

                rebuild();
              },
            ),
            const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }

  Widget buildCategoryList(
    AsyncSnapshot<List<Category>> snapshot,
    ScrollController sc,
  ) {
    if (!snapshot.hasData) {
      return const LinearProgressIndicator();
    }

    // All the slots have the same width, so the columns stay aligned. There
    // are fewer of them if a word of a name needs it, so none is split or
    // shrunk with big text
    final needed = snapshot.data!.fold<double>(
      76,
      (needed, category) =>
          max(needed, CategoryButtonSelector.widthFor(context, category.name)),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = max(1, constraints.maxWidth ~/ needed);
          final width = constraints.maxWidth / columns;

          return Align(
            alignment: Alignment.center,
            heightFactor: 1,
            child: Wrap(
              runAlignment: WrapAlignment.center,
              runSpacing: 20, // Vertical space
              children: snapshot.data!.map((category) {
                return CategoryButtonSelector(
                  label: category.name,
                  width: width,
                  iconWidget: IconDisplayer.fromCategory(
                    context,
                    category: category,
                    borderRadius: 99999,
                    size: 38,
                    isOutline:
                        selectedCategory?.id == category.id ||
                        selectedCategory?.parentCategoryID == category.id,
                    onTap: () {
                      selectedCategory = category;
                      HapticFeedback.lightImpact();

                      if (searchContoller.text.isNotNullNorEmpty) {
                        searchContoller.text = '';
                      }

                      rebuild();
                    },
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
