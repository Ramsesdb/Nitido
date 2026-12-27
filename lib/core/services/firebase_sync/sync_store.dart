import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/services/firebase_sync/cloud_store.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';

/// Until which document of a collection has been downloaded.
///
/// [seen] is the date of the last one. The next time we ask for the ones after
/// [after], that is a bit earlier: a document could appear in the server after
/// other one with a later date.
typedef SyncCursor = ({int after, int seen});

/// A document of the cloud that could not be saved in this device.
typedef SkippedDocument = ({
  String collection,
  CloudDocument document,
  bool isApplied,
});

/// What the synchronization remembers, inside of the database: if a backup is
/// restored, it goes back in time with the data that it describes.
class SyncStore {
  SyncStore(this.db);

  final AppDB db;

  /// Value of the owner in the databases of the versions that did not save it.
  static const unknownOwner = '?';

  static const _overlap = Duration(seconds: 10);

  Future<String?> read(AppDataKey key) =>
      (db.select(db.appData)..where((row) => row.appDataKey.equalsValue(key)))
          .map((row) => row.appDataValue)
          .getSingleOrNull();

  Future<void> save(AppDataKey key, String? value) => value == null
      ? db.customStatement('DELETE FROM appData WHERE appDataKey = ?', [
          key.name,
        ])
      : db.customStatement('INSERT OR REPLACE INTO appData VALUES (?, ?)', [
          key.name,
          value,
        ]);

  /// Runs [action] in a transaction whose changes will not be uploaded.
  Future<T> withoutTracking<T>(Future<T> Function() action) =>
      db.transaction(() async {
        // The first thing is to write, to wait here for the other processes
        await setTracking(false);
        final result = await action();
        await setTracking(true);

        return result;
      });

  /// Only inside of [withoutTracking].
  Future<void> setTracking(bool isTracked) =>
      save(AppDataKey.syncApplying, isTracked ? null : '1');

  // ------------------------------- Outbox --------------------------------

  Future<Map<String, Set<String>>> readPending() async {
    final pending = <String, Set<String>>{};

    for (final row in await db.select(db.syncPending).get()) {
      pending.putIfAbsent(row.collection, () => {}).add(row.docId);
    }

    return pending;
  }

  Stream<int> watchPendingCount() => db
      .select(db.syncPending)
      .watch()
      .map((rows) => rows.where(_isForCloud).length);

  /// The number of the last change that is waiting, if there is any.
  Future<int?> newestPending() async {
    final rows = await (db.select(
      db.syncPending,
    )..orderBy([(row) => OrderingTerm.desc(row.seq)])).get();

    return rows.firstWhereOrNull(_isForCloud)?.seq;
  }

  static bool _isForCloud(SyncPendingInDB row) =>
      !isOnlyLocal(row.collection, row.docId);

  Future<void> addPending(String collection, String docId) async {
    await removePending(collection, docId);
    await db.customStatement(
      'INSERT INTO syncPending (collection, docId) VALUES (?, ?)',
      [collection, docId],
    );
  }

  Future<void> removePending(String collection, String docId) =>
      db.customStatement(
        'DELETE FROM syncPending WHERE collection = ? AND docId = ?',
        [collection, docId],
      );

  Future<void> removeAllPending(String collection) => db.customStatement(
    'DELETE FROM syncPending WHERE collection = ?',
    [collection],
  );

  // --------------------------- Aliases and skipped ---------------------------

  /// For each collection, the local id of the ones of the cloud that have
  /// another one here.
  Future<Map<String, Map<String, String>>> readAliases() async {
    final aliases = <String, Map<String, String>>{};

    for (final row in await db.select(db.syncAliases).get()) {
      aliases.putIfAbsent(row.collection, () => {})[row.remoteId] = row.localId;
    }

    return aliases;
  }

  Future<List<SkippedDocument>> readSkipped() async => [
    for (final row in await db.select(db.syncSkipped).get())
      (
        collection: row.collection,
        document: CloudDocument(
          row.docId,
          jsonDecode(row.data) as Json,
          updatedAt: row.updatedAt,
        ),
        isApplied: row.isApplied,
      ),
  ];

  /// The documents that the user is missing. The settings that this version
  /// does not know are not among them.
  Future<int> countSkipped() async => (await readSkipped())
      .where((skipped) => !skipped.isApplied)
      .where((skipped) => skipped.collection != 'userSettings')
      .length;

  Future<void> replaceSkipped(List<SkippedDocument> skipped) async {
    await db.delete(db.syncSkipped).go();
    await db.batch(
      (batch) => batch.insertAll(db.syncSkipped, [
        for (final (:collection, :document, :isApplied) in skipped)
          SyncSkippedInDB(
            collection: collection,
            docId: document.id,
            data: jsonEncode(document.data),
            updatedAt: document.updatedAt,
            isApplied: isApplied,
          ),
      ]),
    );
  }

  // -------------------------------- Cursors --------------------------------

  /// `null` if this device has never been synchronized. Empty if it has, but
  /// everything has to be compared again.
  Future<Map<String, SyncCursor>?> readCursors() async {
    final value = await read(AppDataKey.syncCursors);
    if (value == null) return null;

    return {
      for (final MapEntry(key: collection, value: cursor)
          in (jsonDecode(value) as Json).entries)
        collection: (
          after: cursor['after'] as int,
          seen: cursor['seen'] as int,
        ),
    };
  }

  /// Moves the [cursors] after the [downloaded] documents.
  Future<void> advanceCursors(
    Map<String, SyncCursor>? cursors,
    Map<String, List<CloudDocument>> downloaded,
  ) {
    SyncCursor advance(SyncCursor? cursor, List<CloudDocument> documents) {
      final seen = cursor?.seen ?? 0;
      final newest = documents.fold(
        seen,
        (date, doc) => doc.updatedAt > date ? doc.updatedAt : date,
      );

      // If there is nothing new, the last ones have already been read twice
      return newest > seen
          ? (after: newest - _overlap.inMicroseconds, seen: newest)
          : (after: seen, seen: seen);
    }

    return save(
      AppDataKey.syncCursors,
      jsonEncode({
        for (final MapEntry(key: collection, value: documents)
            in downloaded.entries)
          collection: switch (advance(cursors?[collection], documents)) {
            (:final after, :final seen) => {'after': after, 'seen': seen},
          },
      }),
    );
  }

  Future<void> compareEverythingNextTime() async {
    if (await readCursors() != null) {
      await save(AppDataKey.syncCursors, '{}');
    }
  }

  /// See [AppDataKey.syncSerial].
  Future<({String device, int number})?> readSerial() async =>
      parseSerial(await read(AppDataKey.syncSerial));

  static ({String device, int number})? parseSerial(String? value) {
    if (value == null) return null;

    final separator = value.lastIndexOf(':');
    return (
      device: value.substring(0, separator),
      number: int.parse(value.substring(separator + 1)),
    );
  }

  /// Forgets everything about the cloud, as if this device had never been
  /// synchronized.
  Future<void> reset() async {
    for (final table in ['syncPending', 'syncAliases', 'syncSkipped']) {
      await db.customStatement('DELETE FROM $table');
    }
    for (final key in [
      AppDataKey.syncOwner,
      AppDataKey.syncCursors,
      AppDataKey.syncSerial,
      AppDataKey.syncLastSuccess,
      AppDataKey.lastPullAt,
    ]) {
      await save(key, null);
    }
  }
}
