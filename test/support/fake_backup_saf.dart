import 'dart:io';

import 'package:flutter/services.dart';
import 'package:saf_stream/saf_stream_platform_interface.dart';
import 'package:saf_util/saf_util_platform_interface.dart';

/// The Storage Access Framework of Android, with one folder that the user
/// granted and its files in memory.
class FakeBackupSaf {
  static const treeUri =
      'content://com.android.externalstorage.documents/tree/primary%3ACopias';

  /// What the folder picker returns: the folder inside of the granted tree
  static const folderUri = '$treeUri/document/primary%3ACopias';

  /// The content of the files of the folder, by name
  final files = <String, List<int>>{};

  bool hasPermission = true;
  bool exists = true;

  /// Writing leaves half of the file and fails, as with no space left
  bool failsToWrite = false;

  /// The URIs whose permission was released
  final released = <String>[];

  /// The arguments of the last [SafUtilPlatform.pickDirectory]
  bool? persistablePermission;

  /// What the user picks, or null if they cancel
  String? picked = folderUri;

  /// Replaces the platform of the plugins with this one
  void install() {
    SafUtilPlatform.instance = _FakeSafUtil(this);
    SafStreamPlatform.instance = _FakeSafStream(this);
  }

  static String uriOf(String name) =>
      '$folderUri%2F${Uri.encodeComponent(name)}';

  static String _nameOf(String uri) =>
      Uri.decodeComponent(uri.substring('$folderUri%2F'.length));

  SafDocumentFile _file(String name) => SafDocumentFile(
    uri: uriOf(name),
    name: name,
    isDir: false,
    length: files[name]!.length,
    lastModified: 0,
  );

  SafDocumentFile get _folder => SafDocumentFile(
    uri: folderUri,
    name: exists ? 'Copias' : '',
    isDir: true,
    length: 0,
    lastModified: 0,
  );
}

class _FakeSafUtil extends SafUtilPlatform {
  _FakeSafUtil(this.saf);

  final FakeBackupSaf saf;

  @override
  Future<SafDocumentFile?> pickDirectory({
    String? initialUri,
    bool? writePermission,
    bool? persistablePermission,
  }) async {
    saf.persistablePermission = persistablePermission;
    return saf.picked == null ? null : saf._folder;
  }

  @override
  Future<SafDocumentFile?> documentFileFromUri(String uri, bool? isDir) async =>
      saf._folder;

  @override
  Future<SafDocumentFile?> stat(String uri, bool? isDir, {bool? throws}) async {
    if (uri == FakeBackupSaf.folderUri) return saf.exists ? saf._folder : null;

    final name = FakeBackupSaf._nameOf(uri);
    return saf.files.containsKey(name) ? saf._file(name) : null;
  }

  @override
  Future<SafDocumentFile?> child(String uri, List<String> names) async =>
      saf.files.containsKey(names.single) ? saf._file(names.single) : null;

  @override
  Future<bool> hasPersistedPermission(
    String uri, {
    bool checkRead = true,
    bool checkWrite = false,
  }) async => saf.hasPermission && uri == FakeBackupSaf.folderUri;

  @override
  Future<void> releasePersistedPermission(
    String uri, {
    bool read = true,
    bool write = false,
  }) async => saf.released.add(uri);

  @override
  Future<List<SafDocumentFile>> list(String uri) async => [
    for (final name in saf.files.keys) saf._file(name),
  ];

  @override
  Future<SafDocumentFile> rename(String uri, bool isDir, String newName) async {
    saf.files[newName] = saf.files.remove(FakeBackupSaf._nameOf(uri))!;
    return saf._file(newName);
  }

  @override
  Future<void> delete(String uri, bool isDir) async {
    saf.files.remove(FakeBackupSaf._nameOf(uri))!;
  }
}

class _FakeSafStream extends SafStreamPlatform {
  _FakeSafStream(this.saf);

  final FakeBackupSaf saf;

  @override
  Future<SafNewFile> pasteLocalFile(
    String srcPath,
    String treeUri,
    String fileName,
    String mime, {
    bool? overwrite,
    bool? append,
  }) async {
    final bytes = await File(srcPath).readAsBytes();
    if (saf.failsToWrite) {
      // Android never replaces a file when creating one with its name
      final name = saf.files.containsKey(fileName) ? '$fileName (1)' : fileName;
      saf.files[name] = bytes.sublist(0, bytes.length ~/ 2);
      throw PlatformException(code: 'PluginError', message: 'No space left');
    }

    saf.files[fileName] = bytes;
    return SafNewFile(Uri.parse(FakeBackupSaf.uriOf(fileName)), fileName);
  }
}
