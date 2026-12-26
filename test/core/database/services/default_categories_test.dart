import 'package:flutter/material.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/models/category/category.dart';

import '../../../support/app_database.dart';

void main() {
  useAppDatabase();

  setUp(() async {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
        const Locale('es');
    await db.customStatement('DELETE FROM categories');
    await CategoryService.instance.initializeCategories();
  });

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

  test('does not modify nor repeat the categories of the user', () async {
    await db.customStatement(
      "UPDATE categories SET name = 'Mi sueldo' WHERE id = 'C01'",
    );
    await delete('C11');
    await add('mine', 'transporte');
    // Created by the previous versions, with the device in other language
    await delete('C20');
    await add('pve_e10', 'Bank Fees');
    final before = await categories();

    expect(await service.restoreMissingDefaultCategories(), 0);
    expect(await categories(), before);
  });
}
