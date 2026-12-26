import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/default_transaction_values.service.dart';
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

  /// Moves everything that uses the category [fromId] to [toId], and deletes it.
  ///
  /// Its subcategories are kept, next to the ones of the destination.
  Future<void> mergeCategory({
    required String fromId,
    required String toId,
  }) async {
    final (transactions, subcategories) = await db.transaction(() async {
      final destiny = await (db.select(
        db.categories,
      )..where((c) => c.id.equals(toId))).getSingle();

      if (toId == fromId || destiny.parentCategoryID == fromId) {
        throw ArgumentError('A category can not be merged into itself');
      }

      final isMoved = db.transactions.categoryID.equals(fromId);
      final transactions = await (db.select(
        db.transactions,
      )..where((_) => isMoved)).get();

      await (db.update(db.transactions)..where((_) => isMoved)).write(
        TransactionsCompanion(categoryID: Value(toId)),
      );

      final subcategories = await (db.select(
        db.categories,
      )..where((c) => c.parentCategoryID.equals(fromId))).get();
      final parentId = destiny.parentCategoryID ?? toId;

      await (db.update(db.categories)
            ..where((c) => c.parentCategoryID.equals(fromId)))
          .write(CategoriesCompanion(parentCategoryID: Value(parentId)));

      await (db.update(db.pendingImports)
            ..where((p) => p.proposedCategoryId.equals(fromId)))
          .write(PendingImportsCompanion(proposedCategoryId: Value(toId)));

      // The filters of the budgets, the goals and the ones saved by the user
      for (final filter in await db.select(db.transactionFilterSets).get()) {
        final ids = filter.categoriesIds;
        if (ids == null || !ids.contains(fromId)) continue;

        await db
            .update(db.transactionFilterSets)
            .replace(
              filter.copyWith(
                categoriesIds: Value(
                  {for (final id in ids) id == fromId ? toId : id}.toList(),
                ),
              ),
            );
      }

      await (db.delete(db.categories)..where((c) => c.id.equals(fromId))).go();

      final defaults = await DefaultTransactionValuesService.instance
          .getValues()
          .first;

      if (defaults.categoryId == fromId) {
        await DefaultTransactionValuesService.instance.updateValues(
          DefaultTransactionValues(
            categoryId: toId,
            rawStatus: defaults.rawStatus,
            tagIds: defaults.tagIds,
          ),
        );
      }

      return (
        [
          for (final transaction in transactions)
            transaction.copyWith(categoryID: Value(toId)),
        ],
        [
          for (final subcategory in subcategories)
            subcategory.copyWith(parentCategoryID: Value(parentId)),
        ],
      );
    });

    final sync = FirebaseSyncService.instance;

    // All of them are queued now. Each one ends when the server confirms it, so
    // waiting to delete the category would forget it if the app is closed.
    for (final subcategory in subcategories) {
      unawaited(sync.pushCategory(subcategory));
    }
    for (final transaction in transactions) {
      unawaited(sync.pushTransaction(transaction));
    }
    unawaited(sync.deleteCategory(fromId));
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
  ///
  /// The ones with a `pve_` id were created by the onboarding of the previous
  /// versions. They keep it to be the same in all the devices of a user.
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

      // Only the others can be the same category with the id of another version.
      // Two default ones can share a name: "Courses" is C15_1 in English, but
      // C10_1 in French.
      final defaultIds = {for (final item in defaults) item.category.id};
      final otherNames = {
        for (final item in existing)
          if (!defaultIds.contains(item.id)) item.name.toLowerCase(),
      };

      for (final (:category, names: translations) in defaults) {
        if (byId.containsKey(category.id) ||
            names.contains(category.name.toLowerCase()) ||
            translations.any(
              (name) => otherNames.contains(name.toLowerCase()),
            )) {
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
