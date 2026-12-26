import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';

class CategoryService {
  final AppDB db;

  CategoryService._(this.db);
  static final CategoryService instance = CategoryService._(AppDB.instance);

  Future<int> insertCategory(CategoryInDB category) async {
    final toReturn = await db.into(db.categories).insert(category);
    unawaited(FirebaseSyncService.instance.pushCategory(category));
    return toReturn;
  }

  Future<bool> updateCategory(CategoryInDB category) async {
    final toReturn = await db.update(db.categories).replace(category);
    unawaited(FirebaseSyncService.instance.pushCategory(category));
    return toReturn;
  }

  Future<int> deleteCategory(String categoryId) async {
    final toReturn = await (db.delete(
      db.categories,
    )..where((tbl) => tbl.id.equals(categoryId))).go();
    unawaited(FirebaseSyncService.instance.deleteCategory(categoryId));
    await AttachmentsService.instance.cleanUpDeletedOwners();
    return toReturn;
  }

  Stream<List<Category>> getCategories({
    Expression<bool> Function(Categories catTable, Categories parentCatTable)?
    predicate,
    OrderBy Function(Categories catTable, Categories parentCatTable)? orderBy,
    double? limit,
  }) {
    limit ??= -1;

    return db
        .getCategoriesWithFullData(
          predicate: predicate,
          orderBy:
              orderBy ?? (c, pc) => OrderBy([OrderingTerm.asc(c.displayOrder)]),
          limit: limit,
        )
        .watch();
  }

  Stream<List<Category>> getChildCategories({
    required String parentId,
    double? limit,
  }) {
    limit ??= -1;

    return getCategories(
      predicate: (p0, p1) => p0.parentCategoryID.equals(parentId),
      limit: limit,
    );
  }

  Stream<List<Category>> getMainCategories({double? limit}) {
    limit ??= -1;

    return getCategories(
      predicate: (p0, p1) => p0.parentCategoryID.isNull(),
      limit: limit,
    );
  }

  Stream<Category?> getCategoryById(String id) {
    return getCategories(
      predicate: (a, c) => a.id.equals(id),
      limit: 1,
    ).map((res) => res.firstOrNull);
  }

  /// The categories of `assets/sql/initial_categories.json`, in the language of
  /// the device and with every parent before its children. Each one comes with
  /// its names in all the languages.
  Future<List<({CategoryInDB category, Set<String> names})>>
  _getDefaultCategories() async {
    final List<dynamic> json = jsonDecode(
      await rootBundle.loadString('assets/sql/initial_categories.json'),
    );

    // The category initialization is done before the app language is set, so we need to trigger this:
    String systemLang = AppLocaleUtils.findDeviceLocale().languageCode;

    if (!AppLocaleUtils.supportedLocalesRaw.any((lang) => lang == systemLang)) {
      systemLang = 'en';
    }

    ({CategoryInDB category, Set<String> names}) build(
      dynamic item, {
      required String id,
      String? parentId,
    }) {
      final names = Map<String, String>.from(item['names']);

      return (
        category: CategoryInDB(
          id: id,
          displayOrder: 10,
          name: names[systemLang] ?? names['en']!,
          iconId: item['icon'],
          color: parentId == null ? item['color'] : null,
          type: parentId == null
              ? CategoryType.values.byName(item['type'])
              : null,
          parentCategoryID: parentId,
        ),
        names: names.values.toSet(),
      );
    }

    return [
      for (final parent in json) ...[
        build(parent, id: parent['id']),
        for (final (index, child)
            in ((parent['subcategories'] ?? []) as List<dynamic>).indexed)
          build(
            child,
            id: '${parent['id']}_${index + 1}',
            parentId: parent['id'],
          ),
      ],
    ];
  }

  /// Seeds the user categories with the default ones.
  ///
  /// This function is called only when the user database is created.
  Future<void> initializeCategories() async {
    for (final (:category, names: _) in await _getDefaultCategories()) {
      await db.into(db.categories).insert(category);
    }
  }

  /// Creates again the default categories that the user deleted, and returns how
  /// many were missing. The categories that already exist are not modified.
  Future<int> restoreMissingDefaultCategories() async {
    final defaults = await _getDefaultCategories();
    final restored = <CategoryInDB>[];

    await db.transaction(() async {
      final existing = await db.select(db.categories).get();
      final names = {for (final item in existing) item.name.toLowerCase()};
      final byId = {for (final item in existing) item.id: item};

      for (final (:category, names: translations) in defaults) {
        // The names are unique. If there is one in other language, it is the
        // same category with the id of another version.
        if (byId.containsKey(category.id) ||
            translations.any((name) => names.contains(name.toLowerCase()))) {
          continue;
        }

        final parentId = category.parentCategoryID;
        if (parentId != null &&
            (!byId.containsKey(parentId) ||
                byId[parentId]!.parentCategoryID != null)) {
          continue;
        }

        await db.into(db.categories).insert(category);
        byId[category.id] = category;
        names.add(category.name.toLowerCase());
        restored.add(category);
      }
    });

    for (final category in restored) {
      unawaited(FirebaseSyncService.instance.pushCategory(category));
    }

    return restored.length;
  }
}
