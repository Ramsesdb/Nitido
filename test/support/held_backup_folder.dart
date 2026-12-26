import 'dart:async';
import 'dart:io';

import 'package:nitido/core/database/backup/backup_folder.dart';

/// A backup folder where writing a copy waits until the test says so
class HeldBackupFolder extends DirectoryBackupFolder {
  HeldBackupFolder(super.directory);

  /// Completed when a copy starts to be written
  final writing = Completer<void>();

  /// To complete for the writing to go on
  final resume = Completer<void>();

  @override
  Future<BackupFile> write(
    File source,
    String name, {
    String mimeType = 'application/octet-stream',
  }) async {
    writing.complete();
    await resume.future;
    return super.write(source, name, mimeType: mimeType);
  }
}
