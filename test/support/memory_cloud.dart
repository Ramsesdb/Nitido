import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/models/category/category.dart';
import 'package:nitido/core/models/transaction/transaction_type.enum.dart';
import 'package:nitido/core/services/firebase_sync/cloud_store.dart';
import 'package:nitido/core/services/firebase_sync/sync_store.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';

/// The cloud of one user, in memory.
class MemoryCloud implements CloudStore {
  final _documents = <String, Map<String, CloudDocument>>{};

  /// Microseconds since the epoch. It advances a minute in each write.
  int clock = DateTime.utc(2026).microsecondsSinceEpoch;

  bool isOffline = false;

  /// How many times it can be written before losing the connection.
  int? writesLeft;

  /// What it does not accept.
  bool Function(CloudWrite document) rejects = (_) => false;

  /// Runs before answering, as if the network was slow.
  Future<void> Function(String collection)? beforeRead;

  /// Runs just after answering, before the device receives it.
  Future<void> Function(String collection)? onRead;

  int documentsRead = 0;
  int documentsWritten = 0;

  void _connect() {
    if (isOffline) throw const CloudOfflineException('offline');
  }

  @override
  Future<void> ping() async => _connect();

  @override
  Future<List<CloudDocument>> read(String collection, {int? after}) async {
    _connect();
    await beforeRead?.call(collection);

    final documents = [
      for (final doc in (_documents[collection] ?? const {}).values)
        if (after == null || doc.updatedAt > after) doc,
    ]..sort((a, b) => a.id.compareTo(b.id));
    documentsRead += documents.length;
    await onRead?.call(collection);

    return documents;
  }

  @override
  Future<void> write(List<CloudWrite> documents) async {
    _connect();

    if (writesLeft case final left?) {
      if (left == 0) throw const CloudOfflineException('lost');
      writesLeft = left - 1;
    }
    if (documents.length > CloudStore.maxBatchSize) {
      throw StateError('Too many documents');
    }
    if (documents.any(rejects)) throw const CloudRejectedException('no');

    documentsWritten += documents.length;
    clock += const Duration(minutes: 1).inMicroseconds;

    for (final (:collection, :id, :data) in documents) {
      put(collection, id, data);
    }
  }

  @override
  Future<void> delete(String collection, List<String> ids) async {
    _connect();
    ids.forEach(_documents[collection]?.remove ?? (_) {});
  }

  /// Saves a document as if another version of the app had uploaded it.
  void put(String collection, String id, Map<String, dynamic> data) {
    (_documents[collection] ??= {})[id] = CloudDocument(
      id,
      // Fails if there is something that Firestore could not save
      jsonDecode(jsonEncode(data)) as Map<String, dynamic>,
      updatedAt: clock,
    );
  }

  Map<String, dynamic>? operator [](String path) {
    final [collection, id] = path.split('/');
    return _documents[collection]?[id]?.data;
  }

  /// The ones that are not deleted.
  Set<String> ids(String collection) => {
    for (final doc in (_documents[collection] ?? const {}).values)
      if (!doc.isDeleted) doc.id,
  };
}

var _devices = 0;

/// A phone that has just installed the app, with a session of [uid].
class Device {
  Device._(this.db, this.cloud, this.uid, {this.isMain = false}) {
    sync = FirebaseSyncService.forTesting(
      db,
      device: 'device${_devices++}',
      uid: () => uid,
      isAvailable: () => isFirebaseAvailable,
      signOut: () async => uid = null,
      openCloud: (uid) => clouds[uid] ??= cloud,
      isMainDevice: isMain,
    );
  }

  final AppDB db;
  final MemoryCloud cloud;
  final bool isMain;

  /// If there is more than one user.
  final clouds = <String, MemoryCloud>{};

  String? uid;
  bool isFirebaseAvailable = true;
  late final FirebaseSyncService sync;

  static Future<Device> create(
    MemoryCloud cloud, {
    bool isOwner = true,
    String uid = 'me',
  }) async {
    final db = AppDB.forTesting(
      NativeDatabase.memory(
        setup: (db) => db
          ..execute('PRAGMA foreign_keys = ON')
          ..execute('PRAGMA recursive_triggers = ON'),
      ),
    );

    for (final code in ['USD', 'VES', 'EUR']) {
      await db
          .into(db.currencies)
          .insert(
            CurrencyInDB(
              code: code,
              symbol: code,
              name: code,
              decimalPlaces: 2,
              isDefault: true,
              type: 0,
            ),
          );
    }

    final device = Device._(db, cloud, uid);
    await device.addCategory('C03', name: 'Incomes', type: CategoryType.I);
    await device.addCategory('C19', name: 'Expenses', type: CategoryType.B);
    await db.customStatement('DELETE FROM syncPending');

    if (isOwner) await device.sync.claimOwnership();
    return device;
  }

  /// The database of the app itself, to use its services.
  static Future<Device> main(MemoryCloud cloud) async {
    final device = Device._(AppDB.instance, cloud, 'me', isMain: true);
    await SyncStore(device.db).reset();
    await device.sync.claimOwnership();
    return device;
  }

  /// Makes it look like it comes from the previous version of the app, that
  /// downloaded the data for the last time now.
  Future<void> forgetSync({bool everDownloaded = true}) async {
    final store = SyncStore(db);
    await store.reset();
    await store.save(AppDataKey.syncOwner, uid);
    if (everDownloaded) {
      await store.save(AppDataKey.lastPullAt, '${cloud.clock ~/ 1000}');
    }
    cloud.clock += const Duration(minutes: 1).inMicroseconds;
  }

  Future<void> addCategory(
    String id, {
    String? name,
    CategoryType type = CategoryType.E,
    String? parent,
  }) => db
      .into(db.categories)
      .insert(
        CategoryInDB(
          id: id,
          name: name ?? id,
          iconId: 'icon',
          displayOrder: 0,
          color: parent == null ? 'ff0000' : null,
          type: parent == null ? type : null,
          parentCategoryID: parent,
        ),
      );

  Future<void> addAccount(
    String id, {
    String? name,
    String currency = 'USD',
    double iniValue = 0,
    DateTime? trackedSince,
  }) => db
      .into(db.accounts)
      .insert(
        AccountInDB(
          id: id,
          name: name ?? id,
          iniValue: iniValue,
          date: DateTime(2020),
          type: AccountType.normal,
          iconId: 'icon',
          displayOrder: 0,
          currencyId: currency,
          trackedSince: trackedSince,
        ),
      );

  Future<TransactionInDB> addTransaction(
    String id,
    double value,
    String account, {
    String? to,
    String category = 'C19',
    TransactionInDB Function(TransactionInDB transaction)? change,
  }) async {
    final transaction = TransactionInDB(
      id: id,
      date: DateTime(2026, 1, 2, 3, 4),
      accountID: account,
      receivingAccountID: to,
      categoryID: to == null ? category : null,
      value: value,
      type: to != null
          ? TransactionType.transfer
          : value < 0
          ? TransactionType.expense
          : TransactionType.income,
      isHidden: false,
      createdAt: DateTime(2025),
    );

    final changed = change?.call(transaction) ?? transaction;
    await db.into(db.transactions).insert(changed);
    return changed;
  }

  Future<void> addTag(String id, {String? name}) => db
      .into(db.tags)
      .insert(
        TagInDB(id: id, name: name ?? id, color: 'ff0000', displayOrder: 0),
      );

  Future<void> delete(TableInfo table, String id) => db.customStatement(
    'DELETE FROM ${table.actualTableName} WHERE id = ?',
    [id],
  );

  /// The value of each transaction, by its id.
  Future<Map<String, double>> transactions() async => {
    for (final row in await db.select(db.transactions).get()) row.id: row.value,
  };

  /// `name currency` of each account, by its id.
  Future<Map<String, String>> accounts() async => {
    for (final row in await db.select(db.accounts).get())
      row.id: '${row.name} ${row.currencyId}',
  };

  Future<TransactionInDB> transaction(String id) => (db.select(
    db.transactions,
  )..where((row) => row.id.equals(id))).getSingle();

  Future<int> pending() async => (await db.select(db.syncPending).get()).length;

  Future<void> close() => db.close();
}
