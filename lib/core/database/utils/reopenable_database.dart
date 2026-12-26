import 'package:drift/backends.dart';

/// Opens the database with [opener] when it is used for the first time, like
/// `LazyDatabase` does. But if it can not be opened or migrated, the next query
/// tries it again with a new connection: Drift would fail with the same error
/// until the app is restarted.
class ReopenableDatabase extends QueryExecutor {
  ReopenableDatabase(this.opener);

  final Future<QueryExecutor> Function() opener;

  Future<QueryExecutor>? _opening;
  QueryExecutor? _database;

  QueryExecutor get _opened =>
      _database ?? (throw StateError('The database is not open'));

  @override
  SqlDialect get dialect => SqlDialect.sqlite;

  @override
  Future<bool> ensureOpen(QueryExecutorUser user) async {
    final opening = _opening ??= opener();

    try {
      final database = _database ?? await opening;
      final isOpen = await database.ensureOpen(user);
      _database = database;
      return isOpen;
    } catch (_) {
      // Only once, although several queries were waiting for it
      if (identical(_opening, opening)) {
        _opening = null;
        _database = null;
        opening.then((database) => database.close()).ignore();
      }
      rethrow;
    }
  }

  @override
  Future<void> close() async => _database?.close();

  @override
  QueryExecutor beginExclusive() => _opened.beginExclusive();

  @override
  TransactionExecutor beginTransaction() => _opened.beginTransaction();

  @override
  Future<void> runBatched(BatchedStatements statements) =>
      _opened.runBatched(statements);

  @override
  Future<void> runCustom(String statement, [List<Object?>? args]) =>
      _opened.runCustom(statement, args);

  @override
  Future<int> runDelete(String statement, List<Object?> args) =>
      _opened.runDelete(statement, args);

  @override
  Future<int> runInsert(String statement, List<Object?> args) =>
      _opened.runInsert(statement, args);

  @override
  Future<List<Map<String, Object?>>> runSelect(
    String statement,
    List<Object?> args,
  ) => _opened.runSelect(statement, args);

  @override
  Future<int> runUpdate(String statement, List<Object?> args) =>
      _opened.runUpdate(statement, args);
}
