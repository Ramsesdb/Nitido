import 'package:nitido/core/services/firebase_sync/sync_result.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// What a synchronization has done, for the user.
String syncResultMessage(Translations translations, SyncResult result) {
  final t = translations.backup.sync;

  return switch (result.status) {
    SyncStatus.done => [
      t.done(uploaded: result.uploaded, downloaded: result.downloaded),
      if (result.skipped > 0) t.skipped(n: result.skipped),
      if (result.rejected > 0) t.rejected(n: result.rejected),
    ].join(' '),
    SyncStatus.offline => t.offline,
    SyncStatus.signedOut => t.signed_out,
    SyncStatus.disabled => t.disabled,
    SyncStatus.notOwner => t.not_owner,
    SyncStatus.restoredBackup => t.restored_backup,
    SyncStatus.failed => t.failed,
  };
}
