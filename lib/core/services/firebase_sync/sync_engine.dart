import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/firebase_sync/cloud_store.dart';
import 'package:nitido/core/services/firebase_sync/sync_avatar.dart';
import 'package:nitido/core/services/firebase_sync/sync_downloader.dart';
import 'package:nitido/core/services/firebase_sync/sync_rows.dart';
import 'package:nitido/core/services/firebase_sync/sync_store.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';
import 'package:nitido/core/services/firebase_sync/sync_uploader.dart';

/// The session has changed while the documents were being downloaded.
class OwnerChangedException implements Exception {
  const OwnerChangedException();
}

/// The database was replaced by a backup while it was being synchronized.
class DatabaseReplacedException implements Exception {
  const DatabaseReplacedException();
}

/// Which side to trust when both have a different version of something.
enum SyncPreference {
  /// The newest one, as far as we know.
  newest,
  device,
  cloud,
}

/// Synchronizes the database with the documents of one user.
class SyncEngine {
  SyncEngine(
    this.db,
    this.cloud, {
    required this.uid,
    required this.deviceId,
    required this.lastSerial,
    required String? serial,
    required this.onLegacyCredentials,
    required this.onSettingsChanged,
  }) : _serial = serial,
       _store = SyncStore(db),
       _uploader = SyncUploader(db, cloud, deviceId: deviceId),
       _collections = [
         for (final table in SyncTable.of(db)) table.collection,
         SyncAvatar.collection,
       ];

  final AppDB db;
  final CloudStore cloud;
  final String uid;
  final String deviceId;

  /// The number of the last synchronization of this device.
  final int lastSerial;

  /// The [AppDataKey.syncSerial] that the database has to have. If it has
  /// another one, it is not the same database as when we started.
  String? _serial;

  /// Saves the secrets that the previous versions uploaded. They are deleted
  /// from the cloud after it.
  final Future<void> Function(Json credentials, {required bool hadHiddenMode})
  onLegacyCredentials;

  final void Function(Map<SettingKey, String?> settings) onSettingsChanged;

  final SyncStore _store;
  final SyncUploader _uploader;
  final List<String> _collections;

  static const _credentials = 'credentials';

  /// The collections in the order in which they have to be read: the ones that
  /// others refer to go first, and wait for the previous ones.
  ///
  /// The other device could be uploading in the meantime. It moves the
  /// transactions of a category before deleting it, so if we see that it is
  /// deleted we also have to see where they are now.
  static const _readingOrder = [
    [_credentials, 'userSettings', SyncAvatar.collection, 'currencies'],
    ['categories', 'accounts', 'tags', 'debts', 'exchangeRates'],
    ['transactions'],
    ['transactionTags', 'savedFilters', 'budgets', 'goals'],
  ];

  /// What the previous versions only uploaded when the user asked for it, so
  /// the document could be older than what this device has.
  static const _uploadedByHand = {
    'userSettings',
    'exchangeRates',
    SyncAvatar.collection,
  };

  /// What a new installation creates with the same ids as any other one.
  static const _seeded = ['categories', 'tags', 'userSettings', 'currencies'];

  Future<UploadResult> upload() => _uploader.upload(check: _checkDatabase);

  /// Downloads what is new. If it is the first time, or with [everything], it
  /// compares all the documents, and leaves in the outbox what the cloud lacks.
  ///
  /// Everything is saved in one transaction. If something fails or the app is
  /// closed in the middle, the next time starts again from the same point.
  Future<int> download({
    bool everything = false,
    SyncPreference preference = SyncPreference.newest,
  }) async {
    final cursors = await _store.readCursors();
    // They are empty when everything has to be compared again
    final isComplete = everything || cursors == null || cursors.isEmpty;

    final documents = await _read(isComplete ? null : cursors);
    await _removeCredentials(documents);

    // The versions without cursors only saved when they tried to download, with
    // the clock of the phone. It does not mean that they could.
    final lastPullAt = switch (await _store.read(AppDataKey.lastPullAt)) {
      final date? when cursors == null => switch (int.tryParse(date)) {
        final milliseconds? => milliseconds * 1000,
        null => null,
      },
      _ => null,
    };

    bool cloudWins(String collection, CloudDocument doc, [Json? local]) {
      switch (preference) {
        case SyncPreference.cloud:
          return true;
        case SyncPreference.device:
          return false;
        case SyncPreference.newest:
          if (!isComplete) return true;
          if (cursors != null) {
            return doc.updatedAt > (cursors[collection]?.seen ?? 0);
          }
          if (lastPullAt == null) return true;

          // The first time after updating the app. The previous versions
          // uploaded almost everything at once, but there was a lot that they
          // could not download, so the cloud is the one that is up to date.
          if (doc.isLegacy && _uploadedByHand.contains(collection)) {
            return doc.updatedAt > lastPullAt;
          }

          // Unless it was written here later, for instance without a session
          final modifiedAt = local?['modifiedAt'] as String?;
          return modifiedAt == null ||
              DateTime.parse(modifiedAt).microsecondsSinceEpoch <=
                  doc.updatedAt;
      }
    }

    final avatar = await _downloadAvatar(
      documents[SyncAvatar.collection]!,
      isComplete: isComplete,
      cloudWins: cloudWins,
    );

    final result = await _store.withoutTracking(() async {
      if (await _store.read(AppDataKey.syncOwner) != uid) {
        throw const OwnerChangedException();
      }
      await _checkDatabase();

      if (cursors == null &&
          lastPullAt == null &&
          preference == SyncPreference.newest) {
        // Nobody has said that these changes are better than what the user
        // already had in the cloud: they can come from the onboarding. What the
        // cloud does not have is uploaded anyway.
        for (final collection in _seeded) {
          await _store.removeAllPending(collection);
        }
      }

      final result = await SyncDownloader(
        db,
        documents,
        isComplete: isComplete,
        cloudWins: cloudWins,
        lastPullAt: preference == SyncPreference.newest ? lastPullAt : null,
        acceptsLostTransactions: preference == SyncPreference.cloud,
      ).save();

      if (avatar != null) await SyncAvatar(db).replaceWith(avatar.photo);

      await _store.advanceCursors(cursors, documents);
      await countSync();

      return result;
    });

    for (final id in result.deletedTransactions) {
      await AttachmentsService.forTesting(
        db,
      ).deleteByOwner(ownerType: AttachmentOwnerType.transaction, ownerId: id);
    }

    if (result.settings.isNotEmpty) onSettingsChanged(result.settings);

    return result.changes + (avatar == null ? 0 : 1);
  }

  /// Leaves in the outbox everything that is needed to make the cloud the same
  /// as this device, even deleting what this device does not have.
  Future<void> prepareReplacement() async {
    final documents = await _read(null);
    await _removeCredentials(documents);

    await _store.withoutTracking(() async {
      await _checkDatabase();
      await _store.reset();
      _serial = null;
      await _store.save(AppDataKey.syncOwner, uid);

      for (final table in SyncTable.of(db)) {
        final all = await SyncRows(db).read(table);
        final local = {...all}..removeWhere((_, row) => !table.isUploaded(row));
        final remote = {
          for (final doc in documents[table.collection]!) doc.id: doc,
        };

        for (final docId in {...local.keys, ...remote.keys}) {
          if (docId == legacySettingsId ||
              // The cloud could have the real one
              isPlaceholder(table.collection, all[docId] ?? const {}) ||
              isOnlyLocal(table.collection, docId)) {
            continue;
          }

          final doc = remote[docId];
          final isSame = local.containsKey(docId)
              ? doc != null && SyncDownloader.isSame(local[docId]!, doc)
              : doc == null || doc.isDeleted;

          if (!isSame) await _store.addPending(table.collection, docId);
        }
      }

      await _store.addPending(SyncAvatar.collection, SyncAvatar.docId);
      await _store.advanceCursors(null, documents);
      await countSync();
    });

    await cloud.delete('userSettings', [legacySettingsId]);
  }

  /// Whether the cloud has something that the user has written.
  Future<bool> hasData() async {
    for (final collection in ['accounts', 'debts', 'goals', 'budgets']) {
      final documents = await cloud.read(collection);
      if (documents.any((doc) => !doc.isDeleted)) return true;
    }

    return false;
  }

  /// Deletes every document. Returns how many there were.
  Future<int> deleteCloudData() async {
    var deleted = 0;

    for (final collection in [..._collections, _credentials]) {
      final ids = [for (final doc in await cloud.read(collection)) doc.id];

      for (final batch in ids.slices(CloudStore.maxBatchSize)) {
        await cloud.delete(collection, batch);
        deleted += batch.length;
      }
    }

    return deleted;
  }

  Future<Map<String, List<CloudDocument>>> _read(
    Map<String, SyncCursor>? cursors,
  ) async {
    final documents = <String, List<CloudDocument>>{};

    for (final collections in _readingOrder) {
      await Future.wait([
        for (final collection in collections)
          cloud
              .read(collection, after: cursors?[collection]?.after)
              .then((docs) => documents[collection] = docs),
      ]);
    }
    assert(
      _collections.every(documents.containsKey),
      'There is a collection that is not in _readingOrder',
    );

    return documents;
  }

  /// Has to run in the same transaction as the changes that it protects.
  Future<void> _checkDatabase() async {
    if (await _store.read(AppDataKey.syncSerial) != _serial) {
      throw const DatabaseReplacedException();
    }
  }

  Future<void> _removeCredentials(
    Map<String, List<CloudDocument>> documents,
  ) async {
    final credentials = documents.remove(_credentials)!;
    if (credentials.isEmpty) return;

    // If this device has already downloaded them once, the ones that it lacks
    // are because the user deleted them
    if (await _store.read(AppDataKey.lastPullAt) == null) {
      final legacySettings = documents['userSettings']!
          .firstWhereOrNull((doc) => doc.id == legacySettingsId)
          ?.data['values'];

      for (final doc in credentials) {
        await onLegacyCredentials(
          doc.data,
          hadHiddenMode:
              legacySettings is Map &&
              legacySettings[SettingKey.hiddenModeEnabled.name] == '1',
        );
      }
    }

    await cloud.delete(_credentials, [for (final doc in credentials) doc.id]);
  }

  /// The photo is a file, so it is written before the transaction. Returns
  /// `null` if the current one (or none) is the right one.
  Future<({AttachmentInDB? photo})?> _downloadAvatar(
    List<CloudDocument> documents, {
    required bool isComplete,
    required CloudWins cloudWins,
  }) async {
    final avatar = SyncAvatar(db);
    final current = await avatar.read();
    final doc = documents.firstWhereOrNull((doc) => doc.id == SyncAvatar.docId);

    Future<void> upload() =>
        _store.addPending(SyncAvatar.collection, SyncAvatar.docId);

    final pending = await _store.readPending();
    if (pending.containsKey(SyncAvatar.collection)) return null;

    if (doc == null) {
      if (isComplete && current != null) await upload();
      return null;
    }

    final data = doc.isDeleted ? null : doc.data['data'];
    final currentData = current == null
        ? null
        : (await avatar.toDocument(current))?['data'];
    if (data == currentData && (current == null) == doc.isDeleted) return null;

    if (current != null && !cloudWins(SyncAvatar.collection, doc)) {
      await upload();
      return null;
    }

    try {
      return (photo: data == null ? null : await avatar.download(doc.data));
    } on FormatException {
      // It is only a photo: go on without it
      return null;
    }
  }

  /// See [AppDataKey.syncSerial]. It is always greater than the ones before,
  /// even if the database is older than them.
  Future<void> countSync() async {
    await _checkDatabase();
    final serial = await _store.readSerial();
    final last = serial?.device == deviceId ? serial!.number : 0;

    _serial = '$deviceId:${max(last, lastSerial) + 1}';
    await _store.save(AppDataKey.syncSerial, _serial);
  }
}
