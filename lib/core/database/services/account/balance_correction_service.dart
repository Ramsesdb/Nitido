import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/utils/uuid.dart';

/// The balances that the user has checked. From the date of one on, the balance
/// of its account is that one plus what moved after it (see `tables.drift`).
class BalanceCorrectionService {
  BalanceCorrectionService(this.db);

  static final BalanceCorrectionService instance = BalanceCorrectionService(
    AppDB.instance,
  );

  final AppDB db;

  /// Saves that [balance], in the currency of the account, was its money at
  /// [date], now by default.
  Future<BalanceCorrectionInDB> add(
    String accountId,
    double balance, {
    DateTime? date,
  }) async {
    final correction = BalanceCorrectionInDB(
      id: generateUUID(),
      accountID: accountId,
      // The queries compare the dates with milliseconds
      date: DateTime.fromMillisecondsSinceEpoch(
        (date ?? DateTime.now()).millisecondsSinceEpoch,
      ),
      balance: balance,
    );
    await db.into(db.balanceCorrections).insert(correction);

    return correction;
  }

  Future<void> delete(String id) =>
      (db.delete(db.balanceCorrections)..where((c) => c.id.equals(id))).go();

  /// Adds [value] to the balance of the correction [id].
  Future<void> shift(String id, double value) =>
      (db.update(db.balanceCorrections)..where((c) => c.id.equals(id))).write(
        BalanceCorrectionsCompanion.custom(
          balance: db.balanceCorrections.balance + Variable(value),
        ),
      );

  /// The corrections of [accountIds], of all the accounts by default, from the
  /// oldest to the newest.
  Stream<List<BalanceCorrectionInDB>> watch([Iterable<String>? accountIds]) {
    final query = db.select(db.balanceCorrections);
    if (accountIds != null) query.where((c) => c.accountID.isIn(accountIds));

    // Not in SQL: the dates are texts there, and can have different time zones
    return query.watch().map(
      (rows) => rows
        ..sort(
          (a, b) => a.date == b.date
              ? a.id.compareTo(b.id)
              : a.date.compareTo(b.date),
        ),
    );
  }

  /// The one that the balance of the account starts from now.
  Stream<BalanceCorrectionInDB?> watchLatest(String accountId) =>
      watch([accountId]).map((corrections) => corrections.lastOrNull);

  /// Whether the balance of some of the accounts was corrected after [start] and
  /// until [end]. A null date does not limit.
  Stream<bool> watchAnyBetween(
    Iterable<String> accountIds,
    DateTime? start,
    DateTime? end,
  ) {
    final ids = accountIds.toSet();

    // All of them: the same query for every account
    return watch().map(
      (corrections) => corrections.any(
        (c) =>
            ids.contains(c.accountID) &&
            (start == null || c.date.isAfter(start)) &&
            (end == null || !c.date.isAfter(end)),
      ),
    );
  }
}

/// Whether a correction of [accountId] already has what happened at [date]:
/// saving it does not change its balance.
bool isInCorrectedBalance(
  Iterable<BalanceCorrectionInDB> corrections,
  String accountId,
  DateTime date,
) => corrections.any((c) => c.accountID == accountId && !date.isAfter(c.date));

/// Until when the corrections count for the balance at [date]: all of them from
/// now on, also the ones of a phone whose clock is ahead.
DateTime? correctionsUntil(DateTime? date) =>
    date == null ||
        date.isAfter(DateTime.now().subtract(const Duration(minutes: 1)))
    ? null
    : date;
