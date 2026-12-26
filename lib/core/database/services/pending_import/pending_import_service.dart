import 'package:drift/drift.dart';
// The only library with the exception of the databases of other isolates
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/utils/drift_utils.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal_status.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

/// CRUD service for the `pending_imports` table.
///
/// Follows the same singleton + AppDB pattern as [TransactionService].
class PendingImportService {
  final AppDB db;

  PendingImportService._(this.db);

  static final PendingImportService instance = PendingImportService._(
    AppDB.instance,
  );

  /// For testing: create an instance with a custom [AppDB].
  PendingImportService.forTesting(this.db);

  /// Insert a new pending import row.
  ///
  /// Returns the rowid, or `null` if there is already a row with the same
  /// `bankRef` and `accountId` (see the index
  /// `idx_pending_imports_bankref_account_unique`).
  Future<int?> insertPendingImport(PendingImportsCompanion companion) async {
    try {
      return await db.into(db.pendingImports).insert(companion);
    } catch (e) {
      if (_isUniqueViolation(e)) return null;
      rethrow;
    }
  }

  /// SQLITE_CONSTRAINT_UNIQUE. The database of the app runs in another isolate,
  /// and what fails there arrives inside a [DriftRemoteException].
  static bool _isUniqueViolation(Object error) {
    final cause = error is DriftRemoteException ? error.remoteCause : error;
    return cause is SqliteException && cause.extendedResultCode == 2067;
  }

  /// Watch all pending imports, optionally filtered by [status].
  ///
  /// Results are ordered by `createdAt DESC` (newest first).
  Stream<List<PendingImportInDB>> getPendingImports({
    TransactionProposalStatus? status,
  }) {
    final query = db.select(db.pendingImports)
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
      ]);

    if (status != null) {
      query.where((t) => t.status.equals(status.dbValue));
    }

    return query.watch();
  }

  /// Atomically update the status of a pending import.
  ///
  /// If [createdTransactionId] is provided (typically when confirming),
  /// it is persisted alongside the status update.
  Future<int> updatePendingImportStatus(
    String id,
    TransactionProposalStatus newStatus, {
    String? createdTransactionId,
  }) {
    return (db.update(db.pendingImports)..where((t) => t.id.equals(id))).write(
      PendingImportsCompanion(
        status: Value(newStatus.dbValue),
        createdTransactionId: createdTransactionId != null
            ? Value(createdTransactionId)
            : const Value.absent(),
      ),
    );
  }

  /// Saves what the user has decided about a proposal.
  ///
  /// Returns `false`, without changes, if it was not waiting for the user
  /// anymore (e.g. it was confirmed on another screen).
  Future<bool> review(String id, TransactionProposalStatus decision) async {
    final updated =
        await (db.update(db.pendingImports)
              ..where((t) => t.id.equals(id) & _isToReview(t)))
            .write(PendingImportsCompanion(status: Value(decision.dbValue)));
    return updated == 1;
  }

  /// Undoes a decision: it goes back from [from] to [to], without a
  /// transaction.
  ///
  /// Returns `false`, without changes, if it changed in the meantime: it is not
  /// in [from], or it is not linked to [createdTransactionId] anymore.
  Future<bool> revertReview(
    String id, {
    required TransactionProposalStatus from,
    required TransactionProposalStatus to,
    String? createdTransactionId,
  }) async {
    final updated =
        await (db.update(db.pendingImports)..where(
              (t) => buildDriftExpr([
                t.id.equals(id),
                t.status.equals(from.dbValue),
                if (createdTransactionId != null)
                  t.createdTransactionId.equals(createdTransactionId),
              ]),
            ))
            .write(
              PendingImportsCompanion(
                status: Value(to.dbValue),
                createdTransactionId: const Value(null),
              ),
            );
    return updated == 1;
  }

  /// Saves the category suggested for a proposal, unless the user has already
  /// decided about it.
  Future<void> suggestCategory(String id, String categoryId) =>
      (db.update(db.pendingImports)..where(
            (t) =>
                t.id.equals(id) &
                t.status.equals(TransactionProposalStatus.pending.dbValue) &
                t.proposedCategoryId.isNull(),
          ))
          .write(
            PendingImportsCompanion(proposedCategoryId: Value(categoryId)),
          );

  /// Último valor emitido por [watchPendingCount]. Se cachea aquí porque
  /// algunos consumidores (p. ej. el predicado `shouldRender` del registry
  /// del dashboard) necesitan una lectura sincrónica sin suscribirse al
  /// stream. Empieza en `0` (asume "nada pendiente" hasta que el primer
  /// emit del watch pruebe lo contrario).
  int _cachedPendingCount = 0;

  /// Lectura sincrónica del último conteo conocido de pendientes. Es una
  /// proyección barata sobre el stream interno y NO dispara una query —
  /// simplemente devuelve el último valor cacheado por el listener de
  /// [watchPendingCount].
  int get currentPendingCount => _cachedPendingCount;

  /// The ones that the user has to decide about, possible duplicates included:
  /// one of them can be a real movement that is not in the app.
  static Expression<bool> _isToReview(PendingImports t) => t.status.isIn([
    TransactionProposalStatus.pending.dbValue,
    TransactionProposalStatus.duplicate.dbValue,
  ]);

  Future<int> countPending() =>
      db.pendingImports.count(where: _isToReview).getSingle();

  /// Reactive stream of [countPending].
  ///
  /// Useful for the badge on the bottom navigation bar.
  Stream<int> watchPendingCount() {
    final countExpr = db.pendingImports.id.count();

    final query = db.selectOnly(db.pendingImports)
      ..addColumns([countExpr])
      ..where(_isToReview(db.pendingImports));

    // `map().watchSingle()` emite cada vez que cambia el conteo. Usamos un
    // efecto colateral en cada emisión para refrescar el cache sincrónico
    // expuesto por [currentPendingCount]. El listener vive en el stream,
    // así que solo se gasta CPU cuando algún consumidor está suscrito.
    return query.map((row) => row.read(countExpr)!).watchSingle().map((value) {
      _cachedPendingCount = value;
      return value;
    });
  }

  /// Find a pending import by its bank reference number.
  Future<PendingImportInDB?> findByBankRef(String bankRef) =>
      (db.select(db.pendingImports)
            ..where((t) => t.bankRef.equals(bankRef))
            ..limit(1))
          .getSingleOrNull();

  /// Delete rejected pending imports older than [olderThan].
  ///
  /// Housekeeping method — not called in Tanda 1 but defined for future use.
  Future<int> deleteOldRejected({
    Duration olderThan = const Duration(days: 30),
  }) {
    final cutoff = DateTime.now().subtract(olderThan);

    return (db.delete(db.pendingImports)..where(
          (t) =>
              t.status.equals(TransactionProposalStatus.rejected.dbValue) &
              t.createdAt.isSmallerThanValue(cutoff),
        ))
        .go();
  }

  /// Deletes the original texts of what the user decided about a month ago. The
  /// rows stay, to not propose the same movements again.
  Future<int> forgetOldTexts() {
    final oldest = DateTime.now().subtract(const Duration(days: 30));

    return (db.update(db.pendingImports)..where(
          (t) =>
              _isToReview(t).not() &
              t.createdAt.isSmallerThanValue(oldest) &
              t.rawText.equals('').not(),
        ))
        .write(const PendingImportsCompanion(rawText: Value('')));
  }
}
