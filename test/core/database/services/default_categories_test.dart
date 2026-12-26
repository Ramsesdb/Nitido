import 'package:flutter/material.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/models/category/category.dart';

import '../../../support/app_database.dart';

void main() {
  useAppDatabase();

  Future<void> seed(String language) async {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        Locale(language);
    await db.customStatement('DELETE FROM categories');
    await CategoryService.instance.initializeCategories();
  }

  setUp(() => seed('es'));

  Future<Map<String, String>> categories() async => {
    for (final category in await db.select(db.categories).get())
      category.id: category.name,
  };

  Future<void> delete(String id) =>
      db.customStatement('DELETE FROM categories WHERE id = ?', [id]);

  Future<void> add(String id, String name) => db
      .into(db.categories)
      .insert(
        CategoryInDB(
          id: id,
          name: name,
          iconId: 'wallet',
          color: '4385be',
          type: CategoryType.E,
          displayOrder: 0,
        ),
      );

  final service = CategoryService.instance;

  test('creates again the deleted default categories', () async {
    final before = await categories();
    await delete('C11');
    await delete('C10_1');

    expect(await service.restoreMissingDefaultCategories(), 5);
    expect(await categories(), before);
    expect(await service.restoreMissingDefaultCategories(), 0);
  });

  for (final language in [
    'de',
    'en',
    'es',
    'fr',
    'hu',
    'it',
    'tr',
    'uk',
    'zh',
  ]) {
    test('creates again any of the categories in "$language"', () async {
      await seed(language);
      final before = await categories();

      for (final id in before.keys) {
        final isParent = before.containsKey('${id}_1');
        await delete(id);
        expect(
          await service.restoreMissingDefaultCategories(),
          isParent ? greaterThan(1) : 1,
          reason: '$id: ${before[id]}',
        );
        expect(await categories(), before);
      }
    });
  }

  // The names are unique, so with other ids they could not be saved
  for (final language in ['en', 'es']) {
    test('a new device in "$language" takes the ones of the cloud', () async {
      await seed(language);

      const names = {
        'pve_i03': 'Venta de USD',
        'pve_e10': 'Comisiones bancarias',
        'pve_e11': 'Ahorros',
      };
      for (final MapEntry(key: id, value: name) in names.entries) {
        final category = (await (db.select(
          db.categories,
        )..where((row) => row.id.equals('C16'))).getSingle());
        await db
            .into(db.categories)
            .insertOnConflictUpdate(category.copyWith(id: id, name: name));
      }

      expect(await categories(), hasLength(36));
      expect(await categories(), containsPair('pve_e10', names['pve_e10']));
    });
  }

  test('does not modify nor repeat the categories of the user', () async {
    await db.customStatement(
      "UPDATE categories SET name = 'Mi sueldo' WHERE id = 'C01'",
    );
    await delete('C11');
    await add('mine', 'transporte');
    // Created by the previous versions, with the device in other language
    await delete('C18');
    await add('pve_e09', 'Family/Gifts');
    final before = await categories();

    expect(await service.restoreMissingDefaultCategories(), 0);
    expect(await categories(), before);
  });
}
