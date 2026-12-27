import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:nitido/core/constants/fallback_categories.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/firebase_sync/cloud_store.dart';
import 'package:nitido/core/services/firebase_sync/sync_rows.dart';
import 'package:nitido/core/services/firebase_sync/sync_store.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';
import 'package:nitido/core/services/rate_providers/rate_source.dart';
import 'package:nitido/core/utils/logger.dart';

/// Whether a document of the cloud is better than the [local] one that this
/// device has instead. The changes that were not uploaded yet always win.
typedef CloudWins =
    bool Function(String collection, CloudDocument document, [Json? local]);

typedef DownloadResult = ({
  /// Rows added, changed or deleted.
  int changes,

  /// The new values of the settings that have changed.
  Map<SettingKey, String?> settings,

  /// They are not in the database anymore, but their files could be.
  List<String> deletedTransactions,
});

/// Settings of the previous versions: a single document with all of them.
const legacySettingsId = 'all';

const _equality = DeepCollectionEquality();

/// Saves in the database some [documents] of the cloud. Use it only once, and
/// inside of [SyncStore.withoutTracking].
class SyncDownloader {
  SyncDownloader(
    this.db,
    this.documents, {
    required this.isComplete,
    required this.cloudWins,
    this.lastPullAt,
    this.acceptsLostTransactions = false,
  }) : _store = SyncStore(db),
       _rows = SyncRows(db),
       _tables = SyncTable.of(db);

  final AppDB db;

  /// By collection.
  final Map<String, List<CloudDocument>> documents;

  /// Whether [documents] is everything that the cloud has. Then, what is only
  /// in this device is uploaded too.
  final bool isComplete;
  final CloudWins cloudWins;

  /// Only the first time after updating from a version without cursors: when it
  /// tried to download for the last time, in microseconds since the epoch.
  final int? lastPullAt;

  /// Whether to save the transactions of [_isLost], with another category.
  final bool acceptsLostTransactions;

  final SyncStore _store;
  final SyncRows _rows;
  final List<SyncTable> _tables;

  late final Map<String, Set<String>> _pending;
  late final Map<String, Map<String, String>> _aliases;
  late final String? _preferredCurrency;

  /// The documents of the rows that this device has.
  final _local = <String, Map<String, Json>>{};

  final _skipped = <SkippedDocument>[];

  /// The ones that were saved in the past without something.
  final _incomplete = <(String, String)>{};

  /// The id and the date of the ones that could not be saved in the past. They
  /// can be downloaded again.
  final _skippedBefore = <(String, int)>{};

  /// The accounts of the cloud that are not real. See [isPlaceholder].
  final _placeholders = <String>{};

  /// Tags of transactions that were deleted with the id of another device. The
  /// document with ours could still be there.
  final _deletedWithOtherId = <String>{};

  /// When the ones of [_toDelete] were deleted.
  final _deletedAt = <(String, String), int>{};
  final _toUpload = <(String, String)>{};
  final _toDelete = <String, Set<String>>{};

  final _settings = <SettingKey, String?>{};
  var _changes = 0;

  Future<DownloadResult> save() async {
    _pending = await _store.readPending();
    _aliases = await _store.readAliases();

    final incoming = await _incomingDocuments();
    _preferredCurrency = await _readPreferredCurrency(incoming);

    for (final table in _tables) {
      final docs = incoming[table.collection]!;

      // To find the ones with the same name, we need all of them
      _local[table.collection] = isComplete || table.sameName != null
          ? await _rows.read(table)
          : await _rows.read(table, [
              for (final doc in docs) _localIdOf(table, doc),
            ]);

      if (table.sameName == SameName.associate) {
        _aliases[table.collection]?.removeWhere(
          (_, localId) =>
              !_local[table.collection]!.containsKey(localId) &&
              !_isPending(table.collection, localId),
        );
      }

      _findDeleted(table, docs);
    }
    _replacePlaceholders();

    await _keepWhatNewRowsNeed(incoming);
    await _releaseNamesOfDeleted();

    for (final table in _tables) {
      await _saveDocuments(table, incoming[table.collection]!);
      if (isComplete) _uploadWhatCloudLacks(table);
    }

    await _delete();
    await _saveAliases();
    await _store.replaceSkipped(_skipped);

    for (final (collection, docId) in _toUpload) {
      await _store.addPending(collection, docId);
    }

    return (
      changes: _changes,
      settings: _settings,
      deletedTransactions: [...?_toDelete['transactions']],
    );
  }

  /// The new documents and the ones that were skipped before, from the oldest
  /// to the newest.
  Future<Map<String, List<CloudDocument>>> _incomingDocuments() async {
    final byId = {
      for (final table in _tables) table.collection: <String, CloudDocument>{},
    };

    void add(String collection, CloudDocument doc) {
      final others = byId[collection];
      if (others == null || isOnlyLocal(collection, doc.id)) return;

      if (isPlaceholder(collection, doc.data)) {
        _placeholders.add(doc.id);
        return;
      }

      if (doc.updatedAt >= (others[doc.id]?.updatedAt ?? 0)) {
        others[doc.id] = doc;
      }
    }

    for (final (:collection, :document, :isApplied)
        in await _store.readSkipped()) {
      add(collection, document);
      if (isApplied) {
        _incomplete.add((collection, document.id));
      } else {
        _skippedBefore.add((document.id, document.updatedAt));
      }
    }

    for (final MapEntry(key: collection, value: docs) in documents.entries) {
      for (final doc in docs) {
        if (collection != 'userSettings' || doc.id != legacySettingsId) {
          add(collection, doc);
          continue;
        }

        final values = doc.data['values'];
        if (values is! Map) continue;

        for (final MapEntry(:key, :value) in values.entries) {
          add(
            collection,
            CloudDocument('$key', {
              'id': '$key',
              'settingKey': '$key',
              'settingValue': value?.toString(),
            }, updatedAt: doc.updatedAt),
          );
        }
      }
    }

    return byId.map(
      (collection, docs) => MapEntry(
        collection,
        docs.values.sortedBy<num>((doc) => doc.updatedAt),
      ),
    );
  }

  /// The one that the user had when the old documents were uploaded.
  Future<String?> _readPreferredCurrency(
    Map<String, List<CloudDocument>> incoming,
  ) async {
    final key = SettingKey.preferredCurrency;

    for (final doc in incoming['userSettings']!) {
      if (doc.id == key.name && !doc.isDeleted) {
        return doc.data['settingValue'] as String?;
      }
    }

    return (db.select(db.userSettings)
          ..where((row) => row.settingKey.equalsValue(key)))
        .map((row) => row.settingValue)
        .getSingleOrNull();
  }

  String _alias(String collection, String remoteId) =>
      _aliases[collection]?[remoteId] ?? remoteId;

  String _localIdOf(SyncTable table, CloudDocument doc) {
    if (table.collection != 'transactionTags') {
      return _alias(table.collection, doc.id);
    }
    if (doc.data case {
      'transactionID': final String transactionID,
      'tagID': final String tagID,
    }) {
      return '${transactionID}_${_alias('tags', tagID)}';
    }

    // The deleted ones only have the id
    for (final MapEntry(key: remoteId, value: localId)
        in (_aliases['tags'] ?? const <String, String>{}).entries) {
      if (doc.id.endsWith('_$remoteId')) {
        return doc.id.replaceRange(
          doc.id.length - remoteId.length,
          null,
          localId,
        );
      }
    }

    return doc.id;
  }

  bool _isPending(String collection, String docId) =>
      _pending[collection]?.contains(docId) ?? false;

  bool _isDeleted(String collection, String docId) =>
      _toDelete[collection]?.contains(docId) ?? false;

  void _findDeleted(SyncTable table, List<CloudDocument> docs) {
    // The same tag can have several ids, and so several documents for the same
    // transaction. The last one says if it is still there.
    final writtenAt = <String, int>{
      if (table.collection == 'transactionTags')
        for (final doc in docs.where((doc) => !doc.isDeleted))
          _localIdOf(table, doc): doc.updatedAt,
    };

    for (final doc in docs.where((doc) => doc.isDeleted)) {
      final localId = _localIdOf(table, doc);

      if (localId != doc.id && table.collection != 'transactionTags') {
        // The one of this device is another one, and it has its own document
        _aliases[table.collection]?.remove(doc.id);
        continue;
      }
      if (_isPending(table.collection, localId)) continue;
      if ((writtenAt[localId] ?? 0) > doc.updatedAt) continue;

      final current = _local[table.collection]![localId];
      if (current == null) continue;

      if (cloudWins(table.collection, doc, current)) {
        _toDelete.putIfAbsent(table.collection, () => {}).add(localId);
        _deletedAt[(table.collection, localId)] = doc.updatedAt;
        if (localId != doc.id) _deletedWithOtherId.add(localId);
      } else {
        _toUpload.add((table.collection, localId));
      }
    }
  }

  /// The cloud can have an invented account instead of the one of this device,
  /// and the other way around.
  void _replacePlaceholders() {
    final accounts = _local['accounts']!;

    for (final id in _placeholders) {
      if (accounts[id] case final account?
          when !isPlaceholder('accounts', account)) {
        _toUpload.add(('accounts', id));
      }
    }
  }

  /// If an account was deleted in another device, but there is something new in
  /// it, deleting it would lose what the user has written. The account goes
  /// back to the cloud instead. The same for the categories.
  Future<void> _keepWhatNewRowsNeed(
    Map<String, List<CloudDocument>> incoming,
  ) async {
    if (_toDelete.isEmpty) return;

    Future<void> keepRow(String collection, String? id) async {
      if (id == null || !(_toDelete[collection]?.remove(id) ?? false)) return;

      _toUpload.add((collection, id));
      _pending.putIfAbsent(collection, () => {}).add(id);
      // The next queries have to know it
      await _store.addPending(collection, id);
    }

    Future<void> keep(String collection, String query) async {
      if (_toDelete[collection]?.isEmpty ?? true) return;

      for (final row in await db.customSelect(query).get()) {
        await keepRow(collection, row.data.values.single as String?);
      }
    }

    // What was uploaded after deleting it. It could be from this device, that
    // did not know that it was deleted.
    for (final (collection, column, parents) in [
      ('transactions', 'categoryID', 'categories'),
      ('transactions', 'accountID', 'accounts'),
      ('transactions', 'receivingAccountID', 'accounts'),
      ('balanceCorrections', 'accountID', 'accounts'),
      ('categories', 'parentCategoryID', 'categories'),
      ('accounts', 'currencyId', 'currencies'),
      ('debts', 'currencyId', 'currencies'),
    ]) {
      if (_toDelete[parents]?.isEmpty ?? true) continue;

      for (final doc in incoming[collection]!.where((doc) => !doc.isDeleted)) {
        if (doc.data[column] case final String remoteId) {
          final id = _alias(parents, remoteId);

          if (doc.updatedAt > (_deletedAt[(parents, id)] ?? doc.updatedAt)) {
            await keepRow(parents, id);
          }
        }
      }
    }

    String pending(String collection) =>
        "(SELECT docId FROM syncPending WHERE collection = '$collection')";

    await keep(
      'categories',
      'SELECT DISTINCT categoryID FROM transactions '
          'WHERE id IN ${pending('transactions')}',
    );
    await keep(
      'categories',
      'SELECT DISTINCT parentCategoryID FROM categories '
          'WHERE id IN ${pending('categories')}',
    );
    for (final (table, column) in [
      ('transactions', 'accountID'),
      ('transactions', 'receivingAccountID'),
      ('balanceCorrections', 'accountID'),
    ]) {
      await keep(
        'accounts',
        'SELECT DISTINCT $column FROM $table WHERE id IN ${pending(table)}',
      );
    }
    for (final collection in ['accounts', 'debts']) {
      await keep(
        'currencies',
        'SELECT DISTINCT currencyId FROM $collection '
            'WHERE id IN ${pending(collection)}',
      );
    }
  }

  /// Something new could have the name of something deleted. They are not
  /// deleted yet, because their transactions could have been moved.
  Future<void> _releaseNamesOfDeleted() async {
    for (final table in _tables.where((table) => table.sameName != null)) {
      for (final id in _toDelete[table.collection] ?? const <String>{}) {
        final name = '${_local[table.collection]!.remove(id)!['name']} $id';

        await db.customStatement(
          'UPDATE ${table.collection} SET name = ? WHERE id = ?',
          [name, id],
        );
      }
    }
  }

  Future<void> _saveDocuments(
    SyncTable table,
    List<CloudDocument> allDocs,
  ) async {
    var docs = allDocs.where((doc) => !doc.isDeleted).toList();
    if (docs.isEmpty) return;

    if (table.collection == 'categories') {
      bool isSubcategory(CloudDocument doc) =>
          doc.data['parentCategoryID'] != null;

      docs = [...docs.whereNot(isSubcategory), ...docs.where(isSubcategory)];
    }

    final local = _local[table.collection]!;
    final ids = _ReferencedIds(
      accounts: table.collection == 'transactions'
          ? await _currencyByAccount()
          : const {},
      categories: _local['categories']!,
      debts: table.collection == 'transactions' ? await _debts() : const {},
    );
    final rateIds = table.collection == 'exchangeRates'
        ? await _rateIds()
        : <String, String>{};
    final writer = _isWrittenInGroups(table) ? _GroupWriter(this, table) : null;
    final oldNames = await _releaseNamesThatChange(table, docs);

    for (final doc in docs) {
      try {
        var localId = _localIdOf(table, doc);

        if (_isDeleted(table.collection, localId) ||
            _isPending(table.collection, localId) &&
                !_isLocalPlaceholder(table, localId)) {
          continue;
        }

        final isBetter = _isBetter(table, doc, localId);

        if (local[localId] case final current? when !isBetter) {
          if (localId == doc.id && !isSame(current, doc)) {
            _toUpload.add((table.collection, localId));
          }
          continue;
        }

        final document = repairDocument(
          table,
          doc.data,
          isLegacy: doc.isLegacy,
          accountCurrency: ids.accounts[doc.data['accountID']],
          receivingCurrency: ids.accounts[doc.data['receivingAccountID']],
          preferredCurrency: _preferredCurrency,
        );
        if (document == null) continue;

        if (table.collection == 'exchangeRates' && local[localId] == null) {
          // There is only one for each day, and every device downloads its
          // own ones. Only the ones that the user typed can be different.
          final existing = rateIds[_rateKey(document)];

          if (existing != null) {
            if (RateSource.fromDb(document['source'] as String?) !=
                    RateSource.manual ||
                _isPending(table.collection, existing) ||
                !isBetter) {
              continue;
            }

            _addAlias(table, doc.id, existing);
            localId = existing;
            local.addAll(await _rows.read(table, [existing]));
          }
        }

        final current = local[localId];

        final merged = {
          ...defaultsFor(table, document),
          ...?current,
          ...document,
        };
        _translateReferences(table, merged);

        merged['id'] = localId;

        final isUpdated = _keepWhatWasNotUploaded(table, doc, current, merged);

        final isApplied = switch (table.collection) {
          'transactions' => _fixReferences(doc, merged, current, ids),
          'categories' => _fixParent(merged, local),
          _ => true,
        };

        if (table.sameName != null &&
            !await _resolveName(
              table,
              doc,
              merged,
              localId,
              currentName: oldNames[localId] ?? current?['name'] as String?,
            )) {
          continue;
        }

        final before = current == null ? null : _withoutMetadata(current);
        final after = _withoutMetadata(merged);

        // The document could have fields that this version does not know
        if (before == null ||
            before.keys.any(
              (key) => !_equality.equals(before[key], after[key]),
            )) {
          if (writer != null) {
            await writer.add(doc, merged, current);
          } else {
            await _rows.write(table, merged);
          }
          _changes++;

          if (table.collection == 'userSettings') {
            _settings[SettingKey.values.byName(localId)] =
                merged['settingValue'] as String?;
          }
        }

        local[localId] = merged;
        if (table.collection == 'exchangeRates') {
          rateIds[_rateKey(merged)] = localId;
        }

        if (!isApplied) {
          _skip(table, doc, isApplied: true);
        } else if (isUpdated ||
            doc.isLegacy && current != null && _lacksFields(current, doc)) {
          _toUpload.add((table.collection, localId));
        }
      } catch (e) {
        Logger.printDebug(
          'Sync: can not save ${table.collection}/${doc.id}: $e',
        );
        _skip(table, doc, isApplied: false);
      }
    }

    await writer?.flush();
    await _restoreNames(table, oldNames);
  }

  /// The ones that can be thousands. Nothing else in the same table depends on
  /// them, so they do not have to be saved one by one.
  static bool _isWrittenInGroups(SyncTable table) => const {
    'exchangeRates',
    'transactions',
    'transactionTags',
  }.contains(table.collection);

  bool _isLocalPlaceholder(SyncTable table, String localId) =>
      isPlaceholder(table.collection, _local[table.collection]![localId] ?? {});

  bool _isBetter(SyncTable table, CloudDocument doc, String localId) =>
      // Something of it is still missing here
      _incomplete.contains((table.collection, doc.id)) ||
      _isLocalPlaceholder(table, localId) ||
      cloudWins(table.collection, doc, _local[table.collection]![localId]);

  /// The previous versions changed the status of a transaction and the balance
  /// of Binance without uploading them. Returns whether the cloud needs what
  /// this device has.
  bool _keepWhatWasNotUploaded(
    SyncTable table,
    CloudDocument doc,
    Json? current,
    Json merged,
  ) {
    if (current == null || !doc.isLegacy || !_isFromBeforeUpdating(doc)) {
      return false;
    }

    final column = switch (table.collection) {
      // The recurrent ones could not be downloaded, so what this device has can
      // be older
      'transactions' when merged['intervalPeriod'] == null => 'status',
      'accounts' when current['name'] == 'Binance' => 'iniValue',
      _ => null,
    };
    if (column == null || merged[column] == current[column]) return false;

    merged[column] = current[column];
    return true;
  }

  /// The [row] could not be saved after all.
  void _undo(SyncTable table, CloudDocument doc, Json row, Json? before) {
    final id = row['id'] as String;

    if (before == null) {
      _local[table.collection]!.remove(id);
    } else {
      _local[table.collection]![id] = before;
    }

    _changes--;
    _toUpload.remove((table.collection, id));
    _skipped.removeWhere(
      (skipped) =>
          skipped.collection == table.collection &&
          skipped.document.id == doc.id,
    );
    _skip(table, doc, isApplied: false);
  }

  void _skip(SyncTable table, CloudDocument doc, {required bool isApplied}) =>
      _skipped.add((
        collection: table.collection,
        document: doc,
        isApplied: isApplied,
      ));

  static Json _withoutMetadata(Json document) =>
      {...document}..removeWhere((key, _) => key == 'device' || key == 'base');

  /// Whether the document of the cloud says the same as the [local] one. The
  /// previous versions did not upload when a transaction was created, but that
  /// alone is not worth uploading all of them again.
  static bool isSame(Json local, CloudDocument doc) => local.entries.every(
    (field) =>
        _equality.equals(field.value, doc.data[field.key]) ||
        (field.key == 'createdAt' && !doc.data.containsKey('createdAt')),
  );

  /// Whether the document was uploaded by a version that ignored something that
  /// the [local] one has.
  static bool _lacksFields(Json local, CloudDocument doc) => local.entries.any(
    (field) =>
        field.value != null &&
        field.key != 'createdAt' &&
        !doc.data.containsKey(field.key),
  );

  // ------------------------------ References ------------------------------

  void _addAlias(SyncTable table, String remoteId, String localId) =>
      _aliases.putIfAbsent(table.collection, () => {})[remoteId] = localId;

  void _translateReferences(SyncTable table, Json document) {
    for (final MapEntry(key: column, value: collection)
        in table.aliasedReferences.entries) {
      if (document[column] case final String id) {
        document[column] = _alias(collection, id);
      }
    }

    if (document['trFilters'] case final Map<dynamic, dynamic> filter) {
      List<dynamic>? translate(String column, String collection) =>
          (filter[column] as List?)
              ?.map((id) => id is String ? _alias(collection, id) : id)
              .toSet()
              .toList();

      document['trFilters'] = <String, dynamic>{
        ...filter,
        'id': document['filterID'],
        'categoriesIds': translate('categoriesIds', 'categories'),
        'tagsIDs': translate('tagsIDs', 'tags'),
      };
    }
  }

  /// Makes a transaction refer only to what this device has. Returns `false` if
  /// something was missing, and throws if it can not be saved without it.
  bool _fixReferences(
    CloudDocument doc,
    Json transaction,
    Json? current,
    _ReferencedIds ids,
  ) {
    var isComplete = true;

    for (final column in ['accountID', 'receivingAccountID']) {
      final id = transaction[column];

      if (id != null && !ids.accounts.containsKey(id)) {
        throw StateError('The account $id does not exist');
      }
    }

    final categoryID = transaction['categoryID'];
    if (categoryID != null && !ids.categories.containsKey(categoryID)) {
      if (current == null && _isLost(doc)) {
        throw StateError('The category $categoryID does not exist');
      }

      isComplete = false;
      final currentCategory = current?['categoryID'];
      transaction['categoryID'] =
          // It could be about to be deleted
          ids.categories.containsKey(currentCategory)
          ? currentCategory
          : _fallbackCategory(
              TransactionType.values.byName(transaction['type'] as String),
              ids.categories,
            );
    }

    final debtId = transaction['debtId'];
    if (debtId != null && !ids.debts.contains(debtId)) {
      isComplete = false;
      transaction['debtId'] = null;
    }

    return isComplete;
  }

  /// Whether a transaction whose category does not exist could have been deleted
  /// by the user. The previous versions, when a category was deleted, only
  /// deleted its transactions from the device. We can not know it for sure, so
  /// it is counted as skipped instead of changing the balances.
  bool _isLost(CloudDocument doc) =>
      doc.isLegacy &&
      !acceptsLostTransactions &&
      (_skippedBefore.contains((doc.id, doc.updatedAt)) ||
          _isFromBeforeUpdating(doc));

  /// Whether this device could already have seen the document with a version
  /// without cursors.
  bool _isFromBeforeUpdating(CloudDocument doc) => switch (lastPullAt) {
    final date? => doc.updatedAt <= date,
    null => false,
  };

  static String _fallbackCategory(
    TransactionType type,
    Map<String, Json> categories,
  ) {
    final isIncome = type == TransactionType.income;
    final preferred = isIncome
        ? kFallbackIncomeCategoryId
        : kFallbackExpenseCategoryId;

    if (categories.containsKey(preferred)) return preferred;

    return categories.values.firstWhere(
          (category) =>
              category['type'] == CategoryType.B.name ||
              category['type'] ==
                  (isIncome ? CategoryType.I.name : CategoryType.E.name),
        )['id']
        as String;
  }

  bool _fixParent(Json category, Map<String, Json> categories) {
    final parentId = category['parentCategoryID'];
    if (parentId == null) return true;

    final parent = categories[parentId];
    if (parent == null || parentId == category['id']) {
      throw StateError('The category $parentId does not exist');
    }

    // Its parent has been associated to a subcategory: there is only one level
    category['parentCategoryID'] = parent['parentCategoryID'] ?? parentId;
    return true;
  }

  Future<Map<String, String>> _currencyByAccount() async => {
    for (final account in await db.select(db.accounts).get())
      account.id: account.currencyId,
  };

  Future<Set<String>> _debts() async => {
    for (final debt in await db.select(db.debts).get()) debt.id,
  };

  // --------------------------------- Rates ---------------------------------

  static String _rateKey(Json rate) => [
    rate['currencyCode'],
    RateSource.fromDb(rate['source'] as String?).dbValue,
    DateUtils.dateOnly(DateTime.parse(rate['date'] as String).toLocal()),
  ].join(' ');

  Future<Map<String, String>> _rateIds() async {
    final rates = _local['exchangeRates']!;
    final all = isComplete
        ? rates
        : await _rows.read(
            _tables.firstWhere((table) => table.collection == 'exchangeRates'),
          );

    return {
      for (final MapEntry(key: id, value: rate) in all.entries)
        _rateKey(rate): id,
    };
  }

  // --------------------------------- Names ---------------------------------

  /// What is going to have another name must not get in the way of something new
  /// with the name that it had. Returns the names that they had, by id.
  Future<Map<String, String>> _releaseNamesThatChange(
    SyncTable table,
    List<CloudDocument> docs,
  ) async {
    final oldNames = <String, String>{};
    if (table.sameName == null) return oldNames;

    final local = _local[table.collection]!;

    for (final doc in docs) {
      final CloudDocument(:id, :data) = doc;
      final oldName = local[id]?['name'] as String?;
      final name = data['name'];

      if (oldName == null ||
          name is! String ||
          name == oldName ||
          _isNumbered(oldName, name) ||
          _isPending(table.collection, id) ||
          // It is found by its name
          _isLocalPlaceholder(table, id) ||
          !_isBetter(table, doc, id)) {
        continue;
      }

      oldNames[id] = oldName;
      await _rename(table, id, '$oldName $id');
    }

    return oldNames;
  }

  /// Gives back the names to the ones that could not be saved.
  Future<void> _restoreNames(
    SyncTable table,
    Map<String, String> oldNames,
  ) async {
    final local = _local[table.collection]!;

    for (final MapEntry(key: id, value: oldName) in oldNames.entries) {
      if (local[id]?['name'] != '$oldName $id') continue;

      final isFree = local.values.every((row) => row['name'] != oldName);
      await _rename(
        table,
        id,
        isFree ? oldName : _numbered(oldName, local.values),
      );
    }
  }

  Future<void> _rename(SyncTable table, String id, String name) async {
    final local = _local[table.collection]!;

    await db.customStatement(
      'UPDATE ${table.collection} SET name = ? WHERE id = ?',
      [name, id],
    );
    local[id] = {...local[id]!, 'name': name};
  }

  /// Whether [numbered] is the name that [_numbered] gave to a [name].
  static bool _isNumbered(String numbered, String name) =>
      RegExp('^${RegExp.escape(name)} \\(\\d+\\)\$').hasMatch(numbered);

  static String _numbered(String name, Iterable<Json> rows) {
    final names = {for (final row in rows) row['name']};
    var number = 2;
    while (names.contains('$name ($number)')) {
      number++;
    }

    return '$name ($number)';
  }

  /// Two rows can not have the same name. Returns `false` if the [document]
  /// does not have to be saved, because this device already has it.
  Future<bool> _resolveName(
    SyncTable table,
    CloudDocument doc,
    Json document,
    String localId, {
    required String? currentName,
  }) async {
    final local = _local[table.collection]!;
    final name = document['name'] as String;

    final other = local.values.firstWhereOrNull(
      (row) => row['name'] == name && row['id'] != localId,
    );
    if (other == null) return true;

    final otherId = other['id'] as String;
    final current = local[localId];

    if (table.sameName == SameName.associate &&
        current == null &&
        _haveSameUse(document, other, local)) {
      _addAlias(table, doc.id, otherId);
      return false;
    }

    if (table.collection == 'accounts' &&
        current == null &&
        await _isUnusedAccount(other, document)) {
      await _rows.delete(table, [otherId]);
      await _store.removePending(table.collection, otherId);
      _pending[table.collection]?.remove(otherId);
      local.remove(otherId);
      return true;
    }

    // It could already have another name here because of this
    document['name'] = currentName != null && _isNumbered(currentName, name)
        ? currentName
        : _numbered(name, local.values);
    return true;
  }

  /// Tags always have. Two categories do not if one is only for incomes and the
  /// other one only for expenses.
  static bool _haveSameUse(Json a, Json b, Map<String, Json> categories) {
    String? typeOf(Json category) =>
        (category['type'] ?? categories[category['parentCategoryID']]?['type'])
            as String?;

    final types = {typeOf(a), typeOf(b)}..remove(CategoryType.B.name);
    return types.length <= 1;
  }

  /// Whether the [account] can be replaced by [other], that has the same name,
  /// without losing anything: it is empty, nothing refers to it and it has
  /// never been in the cloud. The onboarding creates some like this.
  Future<bool> _isUnusedAccount(Json account, Json other) async {
    if (!isComplete ||
        documents['accounts']!.any((doc) => doc.id == account['id']) ||
        account['iniValue'] != 0 ||
        account['trackedSince'] != null ||
        [
          'currencyId',
          'type',
        ].any((column) => account[column] != other[column])) {
      return false;
    }

    final uses = await db
        .customSelect(
          'SELECT EXISTS (SELECT 1 FROM transactions '
          '  WHERE accountID = ?1 OR receivingAccountID = ?1) '
          'OR EXISTS (SELECT 1 FROM pendingImports '
          '  WHERE accountId = ?1 OR receivingAccountId = ?1) '
          'OR EXISTS (SELECT 1 FROM statementImportBatches '
          '  WHERE accountId = ?1) '
          'OR EXISTS (SELECT 1 FROM balanceCorrections '
          '  WHERE accountID = ?1) '
          'OR EXISTS (SELECT 1 FROM transactionFilterSets '
          '  WHERE INSTR(accountsIDs, ?1) > 0) '
          'OR EXISTS (SELECT 1 FROM userSettings '
          '  WHERE INSTR(settingValue, ?1) > 0) AS isUsed',
          variables: [Variable.withString(account['id'] as String)],
        )
        .getSingle();

    return !uses.read<bool>('isUsed');
  }

  // --------------------------------- The end ---------------------------------

  void _uploadWhatCloudLacks(SyncTable table) {
    final inCloud = {
      for (final doc in documents[table.collection] ?? const <CloudDocument>[])
        if (table.collection != 'accounts' || !_placeholders.contains(doc.id))
          doc.id,
    };

    // The old document with all the settings is enough, until one changes
    if (table.collection == 'userSettings') {
      final legacy = documents[table.collection]?.firstWhereOrNull(
        (doc) => doc.id == legacySettingsId,
      );
      if (legacy?.data['values'] case final Map<dynamic, dynamic> values) {
        inCloud.addAll(values.keys.cast());
      }
    }

    for (final MapEntry(key: docId, value: row)
        in _local[table.collection]!.entries) {
      if (!inCloud.contains(docId) && table.isUploaded(row)) {
        _toUpload.add((table.collection, docId));
      }
    }
  }

  Future<void> _delete() async {
    await _removeWhatWasMoved();
    await _keepTransactionsOfDeletedCategories();

    // What this device had in them, and the other one did not know about, has
    // to be deleted from the cloud too
    await _store.setTracking(true);

    for (final table in _tables.reversed) {
      final ids = _toDelete[table.collection] ?? const <String>{};
      if (ids.isEmpty) continue;

      await _rows.delete(table, ids);
      _changes += ids.length;

      if (table.collection == 'userSettings') {
        for (final id in ids) {
          _settings[SettingKey.values.byName(id)] = null;
        }
      }
    }

    await _store.setTracking(false);

    for (final MapEntry(key: collection, value: ids) in _toDelete.entries) {
      for (final id in ids) {
        await _store.removePending(collection, id);
        _toUpload.remove((collection, id));
      }
    }

    for (final id in _deletedWithOtherId) {
      _toUpload.add(('transactionTags', id));
    }
  }

  Set<String> get _skippedTransactions => {
    for (final (:collection, :document, :isApplied) in _skipped)
      if (collection == 'transactions' && !isApplied) document.id,
  };

  /// If a transaction was moved to an account that is not here yet, it would be
  /// deleted with the one that it had, and the cloud would lose it too. It
  /// waits in the skipped ones instead, with its tags.
  Future<void> _removeWhatWasMoved() async {
    final accounts = _toDelete['accounts'] ?? const <String>{};
    final skipped = _skippedTransactions;
    if (accounts.isEmpty || skipped.isEmpty) return;

    final moved = {
      for (final row in await db.select(db.transactions).get())
        if (skipped.contains(row.id) &&
            (accounts.contains(row.accountID) ||
                accounts.contains(row.receivingAccountID)))
          row.id,
    };
    if (moved.isEmpty) return;

    final tags = _tables.firstWhere(
      (table) => table.collection == 'transactionTags',
    );
    for (final MapEntry(key: id, value: data) in (await _rows.read(
      tags,
    )).entries) {
      if (moved.contains(data['transactionID']) &&
          !_isPending(tags.collection, id) &&
          !_isDeleted(tags.collection, id)) {
        _skip(tags, CloudDocument(id, data, updatedAt: 0), isApplied: false);
      }
    }

    // Nobody notes it down, because the tracking is off
    await _rows.delete(
      _tables.firstWhere((table) => table.collection == 'transactions'),
      moved,
    );
    _changes += moved.length;
  }

  /// The device that deleted a category also deleted the transactions that it
  /// knew about, and says so. The others get another category.
  Future<void> _keepTransactionsOfDeletedCategories() async {
    final deleted = {...?_toDelete['categories']};
    if (deleted.isEmpty) return;

    final categories = {..._local['categories']!}
      ..removeWhere((_, row) => deleted.contains(row['parentCategoryID']));
    final skipped = _skippedTransactions;

    for (final row in await db.select(db.transactions).get()) {
      if (row.categoryID == null ||
          categories.containsKey(row.categoryID) ||
          _isDeleted('transactions', row.id)) {
        continue;
      }

      await db.customUpdate(
        'UPDATE transactions SET categoryID = ? WHERE id = ?',
        variables: [
          Variable.withString(_fallbackCategory(row.type, categories)),
          Variable.withString(row.id),
        ],
        updates: {db.transactions},
      );
      // The cloud has a newer version of the skipped ones
      if (!skipped.contains(row.id)) _toUpload.add(('transactions', row.id));
    }
  }

  Future<void> _saveAliases() async {
    await db.delete(db.syncAliases).go();
    await db.batch(
      (batch) => batch.insertAll(db.syncAliases, [
        for (final MapEntry(key: collection, value: aliases)
            in _aliases.entries)
          for (final MapEntry(key: remoteId, value: localId) in aliases.entries)
            SyncAliasInDB(
              collection: collection,
              remoteId: remoteId,
              localId: localId,
            ),
      ]),
    );
  }
}

/// Saves many rows of a table at once. If one is wrong, tries them one by one to
/// skip only that one.
class _GroupWriter {
  _GroupWriter(this.downloader, this.table);

  final SyncDownloader downloader;
  final SyncTable table;

  static const _size = 500;

  final _waiting = <(CloudDocument, Json row, Json? before)>[];

  Future<void> add(CloudDocument doc, Json row, Json? before) async {
    _waiting.add((doc, row, before));
    if (_waiting.length >= _size) await flush();
  }

  Future<void> flush() async {
    if (_waiting.isEmpty) return;

    final group = [..._waiting];
    _waiting.clear();

    try {
      await downloader._rows.writeAll(table, [
        for (final (_, row, _) in group) row,
      ]);
      downloader.db.notifyUpdates({TableUpdate.onTable(table.table)});
      return;
    } catch (e) {
      Logger.printDebug('Sync: some of ${table.collection} are wrong: $e');
    }

    for (final (doc, row, before) in group) {
      try {
        await downloader._rows.write(table, row);
      } catch (e) {
        Logger.printDebug(
          'Sync: can not save ${table.collection}/${doc.id}: $e',
        );
        downloader._undo(table, doc, row, before);
      }
    }
  }
}

/// What the transactions can refer to.
class _ReferencedIds {
  /// The currency of each account.
  final Map<String, String> accounts;
  final Map<String, Json> categories;
  final Set<String> debts;

  const _ReferencedIds({
    required this.accounts,
    required this.categories,
    required this.debts,
  });
}
