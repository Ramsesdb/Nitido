import 'package:flutter/material.dart' hide Table;
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/onboarding/slides/s10_seeding_overlay.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/utils/personal_ve_seeders.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

import '../../support/app_database.dart';

void main() {
  useAppDatabase();

  setUp(() => db.delete(db.tags).go());

  Future<void> deleteCategories() async {
    // The children are deleted with their parents
    await (db.delete(
      db.categories,
    )..where((row) => row.parentCategoryID.isNull())).go();
  }

  Future<Set<String>> categoryNames() async => {
    for (final category in await db.select(db.categories).get()) category.name,
  };

  for (final locale in AppLocaleUtils.supportedLocales) {
    test('a new user only has the default categories ($locale)', () async {
      TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
          locale;
      await deleteCategories();
      await CategoryService.instance.initializeCategories();
      final names = await categoryNames();

      await PersonalVESeeder.seedAll();

      expect(names, hasLength(36));
      expect(await categoryNames(), names);
      expect([
        for (final tag in await db.select(db.tags).get()) tag.name,
      ], unorderedEquals(['personal', 'emergencia', 'inversion', 'binance']));
    });
  }

  test('it can run again when the accounts were deleted', () async {
    await PersonalVESeeder.seedAll(selectedBankIds: ['banesco']);
    await db.delete(db.accounts).go();
    await PersonalVESeeder.seedAll(selectedBankIds: ['banesco']);

    expect(await db.select(db.accounts).get(), hasLength(4));
    expect(await db.select(db.tags).get(), hasLength(4));
  });

  test('it respects a tag of the user with the same name', () async {
    await db
        .into(db.tags)
        .insert(
          const TagInDB(
            id: 'mine',
            name: 'personal',
            color: 'ff0000',
            displayOrder: 1,
          ),
        );

    await PersonalVESeeder.seedAll();

    final tags = await db.select(db.tags).get();
    expect(tags, hasLength(4));
    expect(tags.singleWhere((tag) => tag.name == 'personal').id, 'mine');
  });

  Future<void> failOnInsert(String table) => db.customStatement(
    'CREATE TRIGGER fail BEFORE INSERT ON $table '
    "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
  );

  test('a failure half way does not save anything', () async {
    await failOnInsert('tags');
    await expectLater(PersonalVESeeder.seedAll(), throwsA(anything));
    await db.customStatement('DROP TRIGGER fail');

    expect(await db.select(db.accounts).get(), isEmpty);

    await PersonalVESeeder.seedAll();
    expect(await db.select(db.tags).get(), hasLength(4));
  });

  testWidgets('the slide lets the user retry when the seed fails', (
    tester,
  ) async {
    var done = 0;

    Future<void> wait() async {
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await tester.runAsync(() => failOnInsert('accounts'));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Slide10SeedingOverlay(
            selectedBankIds: const {},
            onDone: () => done++,
          ),
        ),
      ),
    );
    await wait();

    expect(done, 0);
    await tester.tap(find.byType(TextButton));
    expect(done, 1);

    await tester.runAsync(() => db.customStatement('DROP TRIGGER fail'));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await wait();

    expect(done, 2);
    expect(
      await tester.runAsync(() => db.select(db.accounts).get()),
      hasLength(2),
    );
  });
}
