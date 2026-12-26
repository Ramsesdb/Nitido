import 'dart:convert';

import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';

/// What the user chose to tell the AI. It is only of this device.
class AiChoices {
  const AiChoices({
    this.excludedAccounts = const {},
    this.excludedCategories = const {},
    this.nicknames = const {},
  });

  /// Ids of what the AI is not told about.
  final Set<String> excludedAccounts;
  final Set<String> excludedCategories;

  /// The names that the AI knows the accounts by, by account id.
  final Map<String, String> nicknames;

  static Future<AiChoices> load() async {
    final db = AppDB.instance;
    final row =
        await (db.select(db.appData)..where(
              (t) => t.appDataKey.equalsValue(AppDataKey.aiPasteChoices),
            ))
            .getSingleOrNull();
    final saved = jsonDecode(row?.appDataValue ?? '{}') as Map<String, dynamic>;

    return AiChoices(
      excludedAccounts: {...?saved['excludedAccounts'] as List?},
      excludedCategories: {...?saved['excludedCategories'] as List?},
      nicknames: {...?saved['nicknames'] as Map?},
    );
  }

  Future<void> save() {
    final db = AppDB.instance;
    return db
        .into(db.appData)
        .insertOnConflictUpdate(
          AppDataData(
            appDataKey: AppDataKey.aiPasteChoices,
            appDataValue: jsonEncode({
              'excludedAccounts': excludedAccounts.toList(),
              'excludedCategories': excludedCategories.toList(),
              'nicknames': nicknames,
            }),
          ),
        );
  }
}
