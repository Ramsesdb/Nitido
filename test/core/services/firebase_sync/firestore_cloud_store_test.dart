// The versions of these packages depend on the ones of the plugins
// ignore_for_file: depend_on_referenced_packages

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart'
    hide FieldPath;
// ignore: implementation_imports
import 'package:cloud_firestore_platform_interface/src/method_channel/utils/firestore_message_codec.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/services/firebase_sync/cloud_store.dart';
import 'package:nitido/core/services/firebase_sync/firestore_cloud_store.dart';

final _server = <String, Map<String, dynamic>>{};
final _sources = <Source>{};
var _now = DateTime.utc(2026);
String? _error;

void _checkConnection() {
  if (_error case final code?) {
    throw FirebaseException(plugin: 'cloud_firestore', code: code);
  }
}

/// The part of the plugin that would talk with the native code.
class _Firestore extends FirebaseFirestorePlatform {
  _Firestore() : super(databaseChoice: '(default)');

  @override
  FirebaseFirestorePlatform delegateFor({
    required FirebaseApp app,
    required String databaseId,
  }) => this;

  @override
  CollectionReferencePlatform collection(String path) =>
      _Collection(this, path);

  @override
  DocumentReferencePlatform doc(String path) => _Document(this, path);

  @override
  WriteBatchPlatform batch() => _Batch();
}

class _Collection extends CollectionReferencePlatform {
  _Collection(super.firestore, super.path, [this._after]);

  final Timestamp? _after;

  @override
  Map<String, dynamic> get parameters => {
    'where': <List<dynamic>>[],
    'orderBy': <List<dynamic>>[],
  };

  @override
  QueryPlatform where(List<List<dynamic>> conditions) =>
      _Collection(firestore, path, conditions.single.last as Timestamp);

  @override
  DocumentReferencePlatform doc([String? id]) =>
      _Document(firestore, '$path/$id');

  @override
  Future<QuerySnapshotPlatform> get([
    GetOptions options = const GetOptions(),
  ]) async {
    _sources.add(options.source);
    _checkConnection();

    return QuerySnapshotPlatform(
      [
        for (final MapEntry(key: id, value: data) in _server.entries)
          if (id.startsWith('$path/') &&
              (_after == null ||
                  (data['updatedAt'] as Timestamp).compareTo(_after) > 0))
            _snapshot(firestore, id),
      ],
      [],
      SnapshotMetadataPlatform(false, false),
    );
  }
}

class _Document extends DocumentReferencePlatform {
  _Document(super.firestore, super.path);

  @override
  Future<DocumentSnapshotPlatform> get([
    GetOptions options = const GetOptions(),
  ]) async {
    _sources.add(options.source);
    _checkConnection();
    return _snapshot(firestore, path);
  }
}

DocumentSnapshotPlatform _snapshot(
  FirebaseFirestorePlatform firestore,
  String path,
) => DocumentSnapshotPlatform(
  firestore,
  path,
  _server[path],
  PigeonSnapshotMetadata(hasPendingWrites: false, isFromCache: false),
);

class _Batch extends WriteBatchPlatform {
  final _writes = <void Function()>[];

  @override
  void set(
    String documentPath,
    Map<String, dynamic> data, [
    SetOptions? options,
  ]) => _writes.add(() {
    final values = {...data}..remove('updatedAt');
    // Throws if there is something that can not be sent
    const FirestoreMessageCodec().encodeMessage(values);

    _server[documentPath] = {...values, 'updatedAt': Timestamp.fromDate(_now)};
  });

  @override
  void delete(String documentPath) =>
      _writes.add(() => _server.remove(documentPath));

  @override
  Future<void> commit() async {
    _checkConnection();
    for (final write in _writes) {
      write();
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();

  late CloudStore store;

  setUpAll(() async {
    await Firebase.initializeApp();
    FirebaseFirestorePlatform.instance = _Firestore();
  });

  setUp(() {
    _server.clear();
    _sources.clear();
    _error = null;
    _now = DateTime.utc(2026);
    store = FirestoreCloudStore(FirebaseFirestore.instance, 'me');
  });

  CloudWrite document(String id) => (
    collection: 'goals',
    id: id,
    data: {
      'id': id,
      'device': 'x',
      'amount': 1.5,
      'trFilters': {
        'status': ['pending', null],
      },
    },
  );

  test('writes, reads what is new and deletes, always in the server', () async {
    await store.write([document('a')]);
    expect(_server.keys, ['users/me/goals/a']);

    final first = (await store.read('goals')).single;
    expect(first.id, 'a');
    expect(first.data, document('a').data);
    expect(first.updatedAt, _now.microsecondsSinceEpoch);

    _now = _now.add(const Duration(microseconds: 5));
    await store.write([document('b')]);
    final recent = await store.read('goals', after: first.updatedAt);
    expect(recent.map((doc) => doc.id), ['b']);

    await store.delete('goals', ['a']);
    expect(_server.keys, ['users/me/goals/b']);

    await store.ping();
    expect(_sources, {Source.server});
  });

  test('knows if there is no connection', () async {
    _error = 'unavailable';
    for (final action in [
      store.ping,
      () => store.read('goals'),
      () => store.write([document('a')]),
      () => store.delete('goals', ['a']),
    ]) {
      await expectLater(action(), throwsA(isA<CloudOfflineException>()));
    }
  });

  test('knows if a document is wrong', () async {
    _error = 'invalid-argument';
    await expectLater(
      store.write([document('a')]),
      throwsA(isA<CloudRejectedException>()),
    );
  });

  test('other errors are not hidden', () async {
    _error = 'permission-denied';
    await expectLater(store.ping(), throwsA(isA<FirebaseException>()));
  });
}
