import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nitido/core/services/firebase_sync/cloud_store.dart';

/// Keeps the documents of the user in `users/{uid}/{collection}/{id}`.
class FirestoreCloudStore implements CloudStore {
  FirestoreCloudStore(this._firestore, String uid) : _root = 'users/$uid';

  final FirebaseFirestore _firestore;
  final String _root;

  static const _fromServer = GetOptions(source: Source.server);

  CollectionReference<Map<String, dynamic>> _collection(String name) =>
      _firestore.collection('$_root/$name');

  @override
  Future<void> ping() => _run(
    // It does not exist, and it does not matter
    () => _collection('profile').doc('ping').get(_fromServer),
  );

  @override
  Future<List<CloudDocument>> read(String collection, {int? after}) =>
      _run(() async {
        Query<Map<String, dynamic>> query = _collection(collection);

        if (after != null) {
          query = query.where(
            'updatedAt',
            isGreaterThan: Timestamp.fromMicrosecondsSinceEpoch(after),
          );
        }

        final snapshot = await query.get(_fromServer);

        return [
          for (final doc in snapshot.docs)
            CloudDocument(
              doc.id,
              {...doc.data()}..remove('updatedAt'),
              updatedAt: switch (doc.data()['updatedAt']) {
                final Timestamp date => date.microsecondsSinceEpoch,
                _ => 0,
              },
            ),
        ];
      }, timeout: const Duration(minutes: 2));

  @override
  Future<void> write(List<CloudWrite> documents) => _run(() {
    final batch = _firestore.batch();

    for (final (:collection, :id, :data) in documents) {
      batch.set(_collection(collection).doc(id), {
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    return batch.commit();
  });

  @override
  Future<void> delete(String collection, List<String> ids) => _run(() {
    final batch = _firestore.batch();

    for (final id in ids) {
      batch.delete(_collection(collection).doc(id));
    }

    return batch.commit();
  });

  /// Without connection, Firestore does not fail when writing: it waits until
  /// there is one. The [timeout] is what tells us.
  Future<T> _run<T>(
    Future<T> Function() action, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    try {
      return await action().timeout(timeout);
    } on TimeoutException catch (e) {
      throw CloudOfflineException(e);
    } on FirebaseException catch (e) {
      switch (e.code) {
        case 'unavailable' || 'deadline-exceeded' || 'network-request-failed':
          throw CloudOfflineException(e);
        case 'invalid-argument':
          throw CloudRejectedException(e);
      }
      rethrow;
    }
  }
}
