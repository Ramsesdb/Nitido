import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/services/attachments/attachment_model.dart';
import 'package:nitido/core/services/attachments/attachments_service.dart';
import 'package:nitido/core/services/firebase_sync/sync_tables.dart';
import 'package:nitido/core/utils/uuid.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The photo of the user, that goes in the document `profile/avatar`, encoded
/// in base64.
class SyncAvatar {
  SyncAvatar(this.db) : _attachments = AttachmentsService.forTesting(db);

  static const collection = 'profile';
  static const docId = 'avatar';

  // Keep in sync with `edit_profile_modal.dart` and `user_avatar_display.dart`
  static const _ownerId = 'current';
  static const _role = 'avatar';

  /// A document can not have more than 1 MiB, and base64 needs a third more.
  static const _maxBytes = 400 * 1000;

  final AppDB db;
  final AttachmentsService _attachments;

  Future<Attachment?> read() => _attachments.firstByOwner(
    ownerType: AttachmentOwnerType.userProfile,
    ownerId: _ownerId,
    role: _role,
  );

  /// The document of the [avatar], or `null` if its file is not here (for
  /// instance, after restoring a backup of another device).
  Future<Json?> toDocument(Attachment avatar) async {
    final file = await _attachments.resolveFile(avatar);
    if (!await file.exists()) return null;

    var bytes = await file.readAsBytes();
    var mimeType = avatar.mimeType;

    if (bytes.length > _maxBytes) {
      final photo = _decode(bytes);
      if (photo == null) return null;

      bytes = img.encodeJpg(
        img.copyResize(
          photo,
          width: photo.width >= photo.height ? 512 : null,
          height: photo.height > photo.width ? 512 : null,
        ),
        quality: 80,
      );
      mimeType = 'image/jpeg';
    }

    return {
      'data': base64Encode(bytes),
      'mimeType': mimeType,
      'size': bytes.length,
    };
  }

  /// Writes the file of a [document]. Call [replaceWith] later to use it.
  Future<AttachmentInDB> download(Json document) async {
    final bytes = base64Decode(document['data'] as String);
    final mimeType = document['mimeType'] as String? ?? 'image/jpeg';

    final documents = await getApplicationDocumentsDirectory();
    final id = generateUUID();
    final localPath = p.join(
      'attachments',
      AttachmentOwnerType.userProfile.dbValue,
      '$id${_extensionOf(mimeType)}',
    );

    final file = File(p.join(documents.path, localPath));
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);

    return AttachmentInDB(
      id: id,
      ownerType: AttachmentOwnerType.userProfile.dbValue,
      ownerId: _ownerId,
      localPath: localPath,
      mimeType: mimeType,
      sizeBytes: bytes.length,
      role: _role,
      createdAt: DateTime.now(),
    );
  }

  /// Uses the [avatar] (or none) instead of the current one.
  Future<void> replaceWith(AttachmentInDB? avatar) async {
    final previous = await read();

    if (avatar != null) await db.into(db.attachments).insert(avatar);
    if (previous != null) await _attachments.deleteById(previous.id);
  }

  /// The decoders throw any kind of error with a broken file.
  static img.Image? _decode(Uint8List bytes) {
    try {
      return img.decodeImage(bytes);
    } catch (_) {
      return null;
    }
  }

  static String _extensionOf(String mimeType) =>
      switch (mimeType.toLowerCase()) {
        'image/png' => '.png',
        'image/webp' => '.webp',
        'image/gif' => '.gif',
        _ => '.jpg',
      };
}
