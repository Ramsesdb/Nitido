import 'package:drift/drift.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/services/firebase_sync/cloud_store.dart';
import 'package:nitido/core/services/firebase_sync/sync_avatar.dart';
import 'package:nitido/core/services/firebase_sync/sync_rows.dart';
import 'package:nitido/core/services/firebase_sync/sync_store.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';
import 'package:nitido/core/utils/logger.dart';

typedef UploadResult = ({int uploaded, int rejected});

/// Uploads what the outbox (`syncPending`) says.
class SyncUploader {
  SyncUploader(this.db, this.cloud, {required this.deviceId})
    : _store = SyncStore(db),
      _rows = SyncRows(db),
      _tables = {for (final table in SyncTable.of(db)) table.collection: table};

  final AppDB db;
  final CloudStore cloud;
  final String deviceId;

  final SyncStore _store;
  final SyncRows _rows;
  final Map<String, SyncTable> _tables;

  static const _batchSize = 400;

  /// Before each batch it runs [check], that can throw to stop.
  Future<UploadResult> upload({required Future<void> Function() check}) async {
    var uploaded = 0;
    var rejected = 0;
    var lastSeq = 0;

    while (true) {
      await check();

      final pending =
          await (db.select(db.syncPending)
                ..where((row) => row.seq.isBiggerThanValue(lastSeq))
                ..orderBy([(row) => OrderingTerm.asc(row.seq)])
                ..limit(_batchSize))
              .get();
      if (pending.isEmpty) return (uploaded: uploaded, rejected: rejected);

      lastSeq = pending.last.seq;

      final documents = await _documentsOf(pending);

      for (final batch in _batches(documents)) {
        try {
          await cloud.write([for (final (_, writes) in batch) ...writes]);
        } on CloudRejectedException {
          // Only some of them are wrong
          for (final item in [...batch]) {
            try {
              await cloud.write(item.$2);
            } on CloudRejectedException catch (e) {
              Logger.printDebug('Sync: ${item.$1.docId} was rejected: $e');
              batch.remove(item);
              rejected++;
            }
          }
        }

        await _markAsUploaded([for (final (row, _) in batch) row]);
        uploaded += batch.where((item) => item.$2.isNotEmpty).length;
      }
    }
  }

  /// What has to be written in the cloud for each one of the [pending] rows.
  Future<List<(SyncPendingInDB, List<CloudWrite>)>> _documentsOf(
    List<SyncPendingInDB> pending,
  ) async {
    final aliases = await _store.readAliases();
    final documents = <String, Map<String, Json>>{};

    for (final MapEntry(key: collection, value: table) in _tables.entries) {
      final ids = [
        for (final row in pending)
          if (row.collection == collection) row.docId,
      ];
      if (ids.isNotEmpty) documents[collection] = await _rows.read(table, ids);
    }

    final toReturn = <(SyncPendingInDB, List<CloudWrite>)>[];

    for (final row in pending) {
      final SyncPendingInDB(:collection, :docId) = row;

      if (isOnlyLocal(collection, docId)) {
        toReturn.add((row, const []));
        continue;
      }

      Json? data = documents[collection]?[docId];

      if (data != null && isPlaceholder(collection, data)) {
        toReturn.add((row, const []));
        continue;
      }

      if (collection == SyncAvatar.collection) {
        final avatar = SyncAvatar(db);

        if (await avatar.read() case final photo?) {
          data = await avatar.toDocument(photo);

          if (data == null) {
            // Its file is missing, but the user has not deleted it
            toReturn.add((row, const []));
            continue;
          }
        }
      }

      toReturn.add((
        row,
        [
          (
            collection: collection,
            id: docId,
            data: {
              ...?data,
              'id': docId,
              if (data == null) 'deleted': true,
              'device': deviceId,
            },
          ),
          // Nobody else needs the ones that were the same as the deleted one
          if (data == null)
            for (final remoteId in _otherIds(collection, docId, aliases))
              (
                collection: collection,
                id: remoteId,
                data: {'id': remoteId, 'deleted': true, 'device': deviceId},
              ),
        ],
      ));
    }

    return toReturn;
  }

  /// The other documents that mean the same as this one, because of the aliases.
  static Iterable<String> _otherIds(
    String collection,
    String docId,
    Map<String, Map<String, String>> aliases,
  ) sync* {
    if (collection != 'transactionTags') {
      for (final MapEntry(key: remoteId, value: localId)
          in (aliases[collection] ?? const <String, String>{}).entries) {
        if (localId == docId) yield remoteId;
      }
      return;
    }

    // The id is the one of the transaction, and then the one of the tag
    for (final MapEntry(key: remoteId, value: localId)
        in (aliases['tags'] ?? const <String, String>{}).entries) {
      if (docId.endsWith('_$localId')) {
        final prefix = docId.substring(0, docId.length - localId.length);
        yield '$prefix$remoteId';
      }
    }
  }

  /// The photo is almost as big as a document can be, so it goes alone.
  Iterable<List<(SyncPendingInDB, List<CloudWrite>)>> _batches(
    List<(SyncPendingInDB, List<CloudWrite>)> documents,
  ) sync* {
    var batch = <(SyncPendingInDB, List<CloudWrite>)>[];
    var size = 0;

    for (final document in documents) {
      if (document.$1.collection == SyncAvatar.collection) {
        yield [document];
        continue;
      }
      if (size + document.$2.length > CloudStore.maxBatchSize) {
        yield batch;
        batch = [];
        size = 0;
      }

      batch.add(document);
      size += document.$2.length;
    }

    if (batch.isNotEmpty) yield batch;
  }

  /// The ones that have changed in the meantime have another `seq`, so they are
  /// still pending.
  Future<void> _markAsUploaded(List<SyncPendingInDB> pending) =>
      db.transaction(() async {
        await (db.delete(
          db.syncPending,
        )..where((row) => row.seq.isIn(pending.map((e) => e.seq)))).go();

        // They were older than what we have just uploaded
        await db.batch((batch) {
          for (final SyncPendingInDB(:collection, :docId) in pending) {
            batch.deleteWhere(
              db.syncSkipped,
              (row) =>
                  row.collection.equals(collection) & row.docId.equals(docId),
            );
          }
        });
      });
}
