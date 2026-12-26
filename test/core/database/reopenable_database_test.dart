import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/utils/reopenable_database.dart';

class _Database extends GeneratedDatabase {
  _Database(super.executor);

  int attempts = 0;

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) async {
      if (++attempts == 1) throw StateError('migration failed');
    },
  );
}

void main() {
  test('after a failed migration, the database can be opened again', () async {
    var connections = 0;
    final db = _Database(
      ReopenableDatabase(() async {
        connections++;
        return NativeDatabase.memory();
      }),
    );
    Future<Object?> query() => db.customSelect('SELECT 1').getSingle();

    // Several queries at the same time, as when the app starts
    final failures = await Future.wait([
      for (var i = 0; i < 3; i++)
        query().then<Object?>((_) => null, onError: (Object e) => e),
    ]);
    expect(failures, everyElement(isStateError));

    await query();
    await db.transaction(query);
    expect(db.attempts, 2);
    expect(connections, 2);
    await db.close();
  });
}
