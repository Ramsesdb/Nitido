import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:path/path.dart' as path;
import 'package:saf_stream/saf_stream.dart';
import 'package:saf_util/saf_util.dart';

/// A file of a [BackupFolder]
class BackupFile {
  const BackupFile({required this.name, required this.uri, required this.size});

  final String name;

  /// Its path, or its content URI in Android
  final String uri;

  final int size;
}

/// A folder that the user selected to save copies of the data. Android only
/// gives access to it through the Storage Access Framework.
abstract interface class BackupFolder {
  /// Android only gives content URIs, and the other platforms paths
  factory BackupFolder(String location) => location.startsWith('content://')
      ? SafBackupFolder(location)
      : DirectoryBackupFolder(location);

  /// Asks the user for a folder and returns its location, or null if canceled.
  /// With [remember], Android keeps the permission after the app is closed.
  static Future<String?> pick({bool remember = true}) async {
    if (!Platform.isAndroid) return FilePicker.platform.getDirectoryPath();

    final folder = await SafUtil().pickDirectory(
      writePermission: true,
      persistablePermission: remember,
    );

    return folder?.uri;
  }

  Future<String> displayName();

  /// Whether it exists and can be written, also after closing the app
  Future<bool> isAvailable();

  Future<List<BackupFile>> list();

  /// Copies [source] into a new file called [name]
  Future<BackupFile> write(File source, String name, {String mimeType});

  Future<BackupFile> rename(BackupFile file, String name);

  Future<void> delete(BackupFile file);

  /// Gives back the permission over the folder
  Future<void> release();
}

/// A folder of the file system, where there is no need of permissions
class DirectoryBackupFolder implements BackupFolder {
  DirectoryBackupFolder(this.directory);

  final String directory;

  @override
  Future<String> displayName() async => directory;

  @override
  Future<bool> isAvailable() => Directory(directory).exists();

  @override
  Future<List<BackupFile>> list() async => [
    await for (final entity in Directory(directory).list())
      if (entity is File)
        BackupFile(
          name: path.basename(entity.path),
          uri: entity.path,
          size: (await entity.stat()).size,
        ),
  ];

  @override
  Future<BackupFile> write(
    File source,
    String name, {
    String mimeType = 'application/octet-stream',
  }) async {
    final target = await source.copy(path.join(directory, name));

    return BackupFile(
      name: name,
      uri: target.path,
      size: await target.length(),
    );
  }

  @override
  Future<BackupFile> rename(BackupFile file, String name) async {
    final target = await File(file.uri).rename(path.join(directory, name));

    return BackupFile(name: name, uri: target.path, size: file.size);
  }

  @override
  Future<void> delete(BackupFile file) => File(file.uri).delete();

  @override
  Future<void> release() async {}
}

/// A folder of Android, through the Storage Access Framework
class SafBackupFolder implements BackupFolder {
  SafBackupFolder(this.uri);

  /// The URI that [BackupFolder.pick] returned: the folder, inside of the tree
  /// that the user granted
  final String uri;

  @override
  Future<String> displayName() async {
    final name = (await SafUtil().documentFileFromUri(uri, true))?.name;

    return name == null || name.isEmpty
        ? Uri.decodeComponent(uri.split('/').last)
        : name;
  }

  @override
  Future<bool> isAvailable() async =>
      await SafUtil().hasPersistedPermission(
        uri,
        checkRead: true,
        checkWrite: true,
      ) &&
      await SafUtil().stat(uri, true) != null;

  @override
  Future<List<BackupFile>> list() async => [
    for (final file in await SafUtil().list(uri))
      if (!file.isDir)
        BackupFile(name: file.name, uri: file.uri, size: file.length),
  ];

  @override
  Future<BackupFile> write(
    File source,
    String name, {
    String mimeType = 'application/octet-stream',
  }) async {
    final existed = await SafUtil().child(uri, [name]) != null;

    try {
      final created = await SafStream().pasteLocalFile(
        source.path,
        uri,
        name,
        mimeType,
      );
      final file = await SafUtil().stat(created.uri.toString(), false);

      if (file == null) {
        throw FileSystemException('The file was not created', name);
      }

      return BackupFile(name: file.name, uri: file.uri, size: file.length);
    } catch (_) {
      // The plugin leaves what it could write, that would look like a copy
      if (!existed) await _deleteIfThere(name);
      rethrow;
    }
  }

  Future<void> _deleteIfThere(String name) async {
    try {
      final file = await SafUtil().child(uri, [name]);
      if (file != null) await SafUtil().delete(file.uri, false);
    } catch (e) {
      Logger.printDebug('Can not delete the incomplete file: $e');
    }
  }

  @override
  Future<BackupFile> rename(BackupFile file, String name) async {
    final renamed = await SafUtil().rename(file.uri, false, name);

    return BackupFile(
      name: renamed.name,
      uri: renamed.uri,
      size: renamed.length,
    );
  }

  @override
  Future<void> delete(BackupFile file) => SafUtil().delete(file.uri, false);

  /// Android only releases it with the URI of the tree that was granted
  @override
  Future<void> release() => SafUtil().releasePersistedPermission(
    uri.split('/document/').first,
    read: true,
    write: true,
  );
}
