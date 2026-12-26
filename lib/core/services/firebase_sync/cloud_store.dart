/// A document of the cloud. The dates of [data] are ISO 8601 strings.
class CloudDocument {
  final String id;
  final Map<String, dynamic> data;

  /// When the server saved it, in microseconds since the epoch.
  final int updatedAt;

  const CloudDocument(this.id, this.data, {required this.updatedAt});

  /// What is left of a deleted document, so the other devices know about it.
  bool get isDeleted => data['deleted'] == true;

  /// Uploaded by a version without this field, that made some mistakes.
  bool get isLegacy => !data.containsKey('device');
}

typedef CloudWrite = ({
  String collection,
  String id,
  Map<String, dynamic> data,
});

/// The server could not be reached. Nothing is known about what it has.
class CloudOfflineException implements Exception {
  final Object cause;

  const CloudOfflineException(this.cause);

  @override
  String toString() => 'No connection: $cause';
}

/// The server does not accept some of the documents, and trying again will not
/// change that.
class CloudRejectedException implements Exception {
  final Object cause;

  const CloudRejectedException(this.cause);

  @override
  String toString() => 'Rejected: $cause';
}

/// The documents of one user in the cloud.
///
/// Everything here talks to the server: it throws a [CloudOfflineException]
/// instead of answering with a local copy.
abstract interface class CloudStore {
  /// The most documents that [write] and [delete] accept.
  static const maxBatchSize = 500;

  /// Does nothing, but throws if the server can not be reached.
  Future<void> ping();

  /// The documents of a [collection], or only the ones saved after [after]
  /// (microseconds since the epoch, see [CloudDocument.updatedAt]).
  Future<List<CloudDocument>> read(String collection, {int? after});

  /// Replaces these documents, all of them or none. The server sets their date.
  Future<void> write(List<CloudWrite> documents);

  /// Deletes these documents without leaving any trace. The other devices will
  /// not know about it: to delete something for them too, use a tombstone.
  Future<void> delete(String collection, List<String> ids);
}
