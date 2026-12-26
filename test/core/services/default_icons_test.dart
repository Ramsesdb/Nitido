import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/onboarding/bank_options.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/database/utils/personal_ve_seeders.dart';
import 'package:nitido/core/services/supported_icon/supported_icon_service.dart';

import '../../support/app_database.dart';

/// An icon that is not in the catalog is shown as a «?».
void main() {
  useAppDatabase();

  Future<void> expectShown(Iterable<String> iconIds) async {
    final catalog = SupportedIconService.instance.getAllIcons();
    final missing = <String>[];

    for (final id in {...iconIds}) {
      final icon = catalog.firstWhereOrNull((icon) => icon.id == id);

      if (icon == null) {
        missing.add(id);
      } else {
        // It also fails when the folder is not declared in pubspec.yaml
        await rootBundle.loadString(icon.urlToAssets);
      }
    }

    expect(missing, isEmpty);
  }

  test('every icon of the catalog has its image', () async {
    await expectShown(
      SupportedIconService.instance.getAllIcons().map((icon) => icon.id),
    );
  });

  test('the default categories have an icon', () async {
    await (db.delete(
      db.categories,
    )..where((row) => row.parentCategoryID.isNull())).go();
    await CategoryService.instance.initializeCategories();

    final categories = await db.select(db.categories).get();

    expect(categories, hasLength(36));
    await expectShown(categories.map((category) => category.iconId));
  });

  test('the accounts of the onboarding have an icon', () async {
    await PersonalVESeeder.seedAll(
      selectedBankIds: [for (final bank in kBanks) bank.id],
    );

    final accounts = await db.select(db.accounts).get();

    expect(accounts.length, greaterThan(kBanks.length));
    await expectShown(accounts.map((account) => account.iconId));
  });

  test('the icons written in the code exist', () async {
    final ids = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            !file.path.contains('generated'))
          for (final match in RegExp(
            r"iconId: '(\w+)'",
          ).allMatches(file.readAsStringSync()))
            match.group(1)!,
    ];

    expect(ids, isNotEmpty);
    await expectShown(ids);
  });
}
