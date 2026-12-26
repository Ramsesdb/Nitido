enum SyncStatus {
  done,

  /// The server could not be reached. What is left will be uploaded later.
  offline,

  signedOut,

  /// The user has turned the synchronization off.
  disabled,

  /// The data of this device belongs to another account, or to nobody yet.
  /// Nothing goes up or down until `claimOwnership()`.
  notOwner,

  /// The database was replaced by a backup. The user has to choose between
  /// `replaceCloudWithLocal()` and `downloadEverything()`, because a normal
  /// synchronization would undo the restore.
  restoredBackup,

  /// Something else went wrong. See [SyncResult.error].
  failed,
}

/// What a synchronization has really done.
class SyncResult {
  final SyncStatus status;

  /// Documents saved in the cloud, counting the deleted ones.
  final int uploaded;

  /// Rows of this device that were added, changed or deleted.
  final int downloaded;

  /// Documents of the cloud that can not be saved here for now, for instance
  /// because their account does not exist. They are tried again every time.
  final int skipped;

  /// Changes that the cloud did not accept. They are still pending.
  final int rejected;

  final Object? error;

  const SyncResult(
    this.status, {
    this.uploaded = 0,
    this.downloaded = 0,
    this.skipped = 0,
    this.rejected = 0,
    this.error,
  });

  /// Whether everything is now the same here and in the cloud.
  bool get isComplete =>
      status == SyncStatus.done && skipped == 0 && rejected == 0;

  @override
  String toString() =>
      'SyncResult(${status.name}, uploaded: $uploaded, '
      'downloaded: $downloaded, skipped: $skipped, rejected: $rejected'
      '${error == null ? '' : ', error: $error'})';
}

/// The state of the synchronization, to show it to the user.
class SyncState {
  final bool isRunning;

  /// Changes of this device that are not in the cloud yet.
  final int pending;

  /// The last time that everything was uploaded and downloaded.
  final DateTime? lastSuccess;

  /// How the last synchronization ended, or `null` if there was none since the
  /// app started.
  final SyncResult? lastResult;

  const SyncState({
    this.isRunning = false,
    this.pending = 0,
    this.lastSuccess,
    this.lastResult,
  });
}

enum CloudContent {
  empty,
  hasData,

  /// The server could not be reached: do not take it as empty.
  offline,

  signedOut,

  /// It could not be read for another reason.
  unknown,
}
