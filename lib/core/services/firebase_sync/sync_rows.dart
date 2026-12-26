import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';

/// Reads and writes the rows of this device as documents.
class SyncRows {
  SyncRows(this.db);

  final AppDB db;

  // SQLite does not accept as many variables as we may need
  static const _maxVariables = 500;

  /// The documents of the rows with those [docIds], or of all of them.
  Future<Map<String, Json>> read(
    SyncTable table, [
    Iterable<String>? docIds,
  ]) async {
    final rows = <DataClass>[];

    if (table.collection == 'userSettings') {
      rows.addAll(await _readSettings(docIds));
    } else if (docIds == null) {
      rows.addAll((await db.select(table.table).get()).cast());
    } else {
      for (final ids in docIds.slices(_maxVariables)) {
        final query = db.select(table.table)
          ..where((_) => table.docId.isIn(ids));
        rows.addAll((await query.get()).cast());
      }
    }

    final filters = table.hasFilter && rows.isNotEmpty
        ? {
            for (final filter
                in await db.select(db.transactionFilterSets).get())
              filter.id: filter,
          }
        : const <String, TransactionFilterSetInDB>{};

    final documents = [
      for (final row in rows)
        table.toDocument(row, filter: filters[row.toJson()['filterID']]),
    ];

    return {
      for (final document in documents) document['id'] as String: document,
    };
  }

  /// The database can have settings of a newer version, that Drift can not read.
  Future<List<UserSetting>> _readSettings(Iterable<String>? keys) async {
    final knownKeys = {for (final key in SettingKey.values) key.name};
    final rows = await db.customSelect('SELECT * FROM userSettings').get();

    return [
      for (final row in rows)
        if (row.read<String>('settingKey') case final key
            when knownKeys.contains(key) && (keys?.contains(key) ?? true))
          UserSetting(
            settingKey: SettingKey.values.byName(key),
            settingValue: row.read<String?>('settingValue'),
          ),
    ];
  }

  /// Same as [write], but much faster. If one of them is wrong, none is saved.
  /// It is only for the tables without a filter.
  ///
  /// It does not tell that the table has changed, because Drift would do it for
  /// each group instead of at the end of the whole transaction.
  Future<void> writeAll(SyncTable table, List<Json> documents) =>
      db.transaction(
        () => db.batch((batch) {
          for (final document in documents) {
            final values = _valuesOf(table, document);

            batch.customStatement(_upsertStatement(table, values.keys), [
              for (final value in values.values)
                db.typeMapping.mapToSqlVariable((value as Variable).value),
            ]);
          }
        }),
      );

  static Map<String, Expression> _valuesOf(SyncTable table, Json document) {
    final row = table.fromJson(document, serializer: cloudSerializer);

    // The columns with a null have to be written too
    return (row as Insertable<dynamic>).toColumns(false)
      ..removeWhere((column, _) => table.localColumns.contains(column));
  }

  /// Saves the row of a [document], with every column that it has. The rest are
  /// not touched. Throws if the database does not accept it.
  Future<void> write(SyncTable table, Json document) async {
    final values = _valuesOf(table, document);

    if (table.hasFilter) {
      final filter = TransactionFilterSetInDB.fromJson({
        ...document['trFilters'] as Json,
        'id': document['filterID'],
      }, serializer: cloudSerializer);

      await db.transaction(() async {
        await db
            .into(db.transactionFilterSets)
            .insertOnConflictUpdate(filter.toCompanion(false));
        await _upsert(table, values);
      });
    } else {
      await _upsert(table, values);
    }
  }

  Future<void> _upsert(SyncTable table, Map<String, Expression> values) =>
      db.customInsert(
        _upsertStatement(table, values.keys),
        variables: values.values.cast<Variable>().toList(),
        updates: {table.table},
      );

  static String _upsertStatement(SyncTable table, Iterable<String> columns) {
    final parameters = columns.map((_) => '?').join(', ');
    final updates = columns.map((e) => '$e = excluded.$e').join(', ');

    return 'INSERT INTO ${table.collection} (${columns.join(', ')}) '
        'VALUES ($parameters) '
        'ON CONFLICT (${table.idColumns.join(', ')}) DO UPDATE SET $updates';
  }

  /// Deletes these rows, and what depends on them.
  Future<void> delete(SyncTable table, Iterable<String> docIds) async {
    for (final ids in docIds.slices(_maxVariables)) {
      if (table.hasFilter) {
        // The filter only belongs to it, and it is deleted in cascade
        final filterID =
            table.table.columnsByName['filterID']! as Expression<String>;

        await (db.delete(db.transactionFilterSets)..where(
              (filter) => filter.id.isInQuery(
                db.selectOnly(table.table)
                  ..addColumns([filterID])
                  ..where(table.docId.isIn(ids)),
              ),
            ))
            .go();
      } else {
        await (db.delete(
          table.table,
        )..where((_) => table.docId.isIn(ids))).go();
      }
    }
  }
}
